package com.example.demoapi;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {

    @GetMapping("/")
    public String home() {
        return "API running";
    }

    @GetMapping("/api/hello")
    public String hello() {
        return "hello spring boot";
    }
}