package com.cineverse.controller;

import com.cineverse.entity.Booking;
import com.cineverse.entity.Seat;
import com.cineverse.entity.Show;
import com.cineverse.repository.BookingRepository;
import com.cineverse.repository.ShowRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/bookings")
public class BookingPublicController {

    @Autowired
    private BookingRepository bookingRepository;

    @Autowired
    private ShowRepository showRepository;

    @GetMapping("/seats/{movieId}")
    public List<String> getBookedSeatLabels(
            @PathVariable Long movieId,
            @RequestParam(required = false) String showDate,
            @RequestParam(required = false) String showTime) {
        
        LocalDate parsedDate = showDate != null ? LocalDate.parse(showDate) : LocalDate.now();
        List<Show> shows = showRepository.findByMovieIdAndShowDate(movieId, parsedDate);
        if (shows.isEmpty()) {
            return new ArrayList<>();
        }
        Show show = shows.get(0);

        List<Booking> bookings = bookingRepository.findAll().stream()
                .filter(b -> b.getShow().getId().equals(show.getId()) && !b.getStatus().equals("CANCELLED"))
                .collect(Collectors.toList());

        List<String> bookedSeatLabels = new ArrayList<>();
        for (Booking b : bookings) {
            bookedSeatLabels.addAll(b.getSeats().stream().map(Seat::getSeatLabel).collect(Collectors.toList()));
        }
        return bookedSeatLabels;
    }
}
