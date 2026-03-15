package com.example.demoapi.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import com.example.demoapi.repo.HealthCheckRepository;

@RestController
public class DbCheckController {

    private final HealthCheckRepository repository;

    public DbCheckController(HealthCheckRepository repository) {
        this.repository = repository;
    }

    @GetMapping("/db-check")
    public String dbCheck() {
        long count = repository.count();
        return "db ok, count=" + count;
    }
}