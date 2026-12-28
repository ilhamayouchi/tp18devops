package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;

@SpringBootApplication
@RestController
public class DemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(DemoApplication.class, args);
    }

    private final JdbcTemplate jdbc;

    public DemoApplication(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Value("${app.message}")
    private String message;

    @Value("${app.environment}")
    private String environment;

    @Value("${app.source}")
    private String source;

    record State(String message, String environment, String source, String database) {}

    @GetMapping("/hello")
    public State hello() {
        String database = jdbc.queryForObject("SELECT DATABASE()", String.class);
        return new State(message, environment, source, database);
    }
}
