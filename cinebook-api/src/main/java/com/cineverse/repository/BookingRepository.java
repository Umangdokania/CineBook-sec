package com.cineverse.repository;

import com.cineverse.entity.Booking;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.query.Procedure;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface BookingRepository extends JpaRepository<Booking, Long> {
    List<Booking> findByUserEmail(String userEmail);
    List<Booking> findByShowMovieId(Long movieId);

    @Procedure(procedureName = "book_ticket_transaction")
    Map<String, Object> bookTicketTransaction(
            @Param("p_user_id") Long userId,
            @Param("p_show_id") Long showId,
            @Param("p_seat_ids") String seatIds,
            @Param("p_amount") Double amount,
            @Param("p_payment_method") String paymentMethod
    );
}
