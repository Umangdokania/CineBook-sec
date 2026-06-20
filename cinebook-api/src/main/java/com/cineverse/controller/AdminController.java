package com.cineverse.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @GetMapping("/analytics")
    public ResponseEntity<Map<String, Object>> getAnalytics() {
        String query = "SELECT total_movies, total_bookings, total_revenue, active_users FROM analytics_dashboard_view LIMIT 1";
        Map<String, Object> result = jdbcTemplate.queryForMap(query);
        return ResponseEntity.ok(result);
    }
}
