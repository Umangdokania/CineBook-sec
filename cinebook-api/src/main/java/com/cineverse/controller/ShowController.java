package com.cineverse.controller;

import com.cineverse.entity.Show;
import com.cineverse.repository.ShowRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/shows")
public class ShowController {

    @Autowired
    private ShowRepository showRepository;

    @GetMapping("/movie/{movieId}")
    public List<Show> getShowsForMovie(@PathVariable Long movieId, @RequestParam(required = false) String date) {
        LocalDate showDate = date != null ? LocalDate.parse(date) : LocalDate.now();
        return showRepository.findByMovieIdAndShowDate(movieId, showDate);
    }
}
