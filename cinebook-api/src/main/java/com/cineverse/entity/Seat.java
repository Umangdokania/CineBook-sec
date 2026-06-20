package com.cineverse.entity;

import javax.persistence.*;
import lombok.Data;

@Entity
@Table(name = "seats")
@Data
public class Seat {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "screen_id", nullable = false)
    private Screen screen;

    @Column(name = "seat_label", nullable = false)
    private String seatLabel;

    @Column(name = "seat_type")
    private String seatType = "STANDARD";
}
