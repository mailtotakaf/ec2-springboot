package com.example.demoapi.repo;

import org.springframework.data.jpa.repository.JpaRepository;
import com.example.demoapi.entity.HealthCheckEntity;

public interface HealthCheckRepository extends JpaRepository<HealthCheckEntity, Long> {
}