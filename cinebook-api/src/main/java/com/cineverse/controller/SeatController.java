package com.cineverse.controller;

import com.cineverse.entity.Seat;
import com.cineverse.repository.SeatRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/seats")
public class SeatController {

    @Autowired
    private SeatRepository seatRepository;

    @GetMapping("/screen/{screenId}")
    public List<Seat> getSeatsForScreen(@PathVariable Long screenId) {
        return seatRepository.findByScreenId(screenId);
    }
}
