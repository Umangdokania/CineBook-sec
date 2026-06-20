package com.cineverse.service;

import com.cineverse.dto.BookingRequest;
import com.cineverse.entity.Booking;
import com.cineverse.entity.Seat;
import com.cineverse.entity.Show;
import com.cineverse.entity.User;
import com.cineverse.repository.BookingRepository;
import com.cineverse.repository.SeatRepository;
import com.cineverse.repository.ShowRepository;
import com.cineverse.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class BookingService {

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ShowRepository showRepository;

    @Autowired
    private SeatRepository seatRepository;

    @Autowired
    private PdfGenerationService pdfGenerationService;

    @Autowired
    private EmailService emailService;

    public Booking createBooking(BookingRequest request, String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        if (request.getSeats() == null || request.getSeats().isEmpty()) {
            throw new IllegalArgumentException("At least one seat must be selected.");
        }

        // Parse date and time from frontend
        LocalDate parsedDate = LocalDate.parse(request.getShowDate());
        
        // Find show based on movie, date. Let's just pick the first one for the movie & date for now, or match time if possible.
        // The frontend sends things like "7:30 PM". We need to find the best match or just pick the first show for simplicity.
        List<Show> shows = showRepository.findByMovieIdAndShowDate(request.getMovieId(), parsedDate);
        if (shows.isEmpty()) {
            throw new IllegalArgumentException("No shows available for this movie on the selected date.");
        }
        Show show = shows.get(0);

        List<Seat> availableSeats = seatRepository.findByScreenId(show.getScreen().getId());
        List<Long> seatIds = request.getSeats().stream().map(label -> {
            return availableSeats.stream()
                .filter(s -> s.getSeatLabel().equals(label))
                .findFirst()
                .map(Seat::getId)
                .orElseThrow(() -> new IllegalArgumentException("Seat " + label + " not found for this screen."));
        }).collect(Collectors.toList());

        Double totalAmount = show.getPrice() * seatIds.size();
        String seatIdsStr = seatIds.stream().map(String::valueOf).collect(Collectors.joining(","));

        String paymentMethod = request.getPaymentMethod() != null ? request.getPaymentMethod() : "CREDIT_CARD";

        // Call Stored Procedure for ACID demonstration
        Map<String, Object> result = bookingRepository.bookTicketTransaction(
                user.getId(),
                show.getId(),
                seatIdsStr,
                totalAmount,
                paymentMethod
        );

        String status = (String) result.get("p_status");
        if (!"SUCCESS".equals(status)) {
            throw new RuntimeException("Booking failed due to seat conflict or payment error");
        }

        Long bookingId = Long.valueOf(result.get("p_booking_id").toString());
        Booking savedBooking = bookingRepository.findById(bookingId)
                .orElseThrow(() -> new RuntimeException("Booking created but not found"));

        // Generate PDF and send confirmation email
        byte[] pdfBytes = pdfGenerationService.generateTicketPdf(savedBooking, show.getMovie());
        emailService.sendBookingConfirmation(userEmail, savedBooking, show.getMovie(), pdfBytes);

        return savedBooking;
    }

    public List<Booking> getBookingsForUser(String userEmail) {
        return bookingRepository.findByUserEmail(userEmail);
    }

    public List<Booking> getBookingsForMovie(Long movieId) {
        return bookingRepository.findByShowMovieId(movieId);
    }
}
