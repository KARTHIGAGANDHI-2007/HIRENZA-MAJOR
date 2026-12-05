package com.curiousfreaks.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "users", uniqueConstraints = @UniqueConstraint(name = "uk_users_email", columnNames = "email"))
public class User {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false, length = 100) public String name;
    @Column(nullable = false, length = 150) public String email;
    @JsonIgnore @Column(nullable = false, length = 100) public String password;
    @Column(nullable = false, length = 20) public String role = "STUDENT";
    public int xp = 0;
    public int streak = 0;
    public int longestStreak = 0;
    public LocalDate lastActiveDate;
    @Column(nullable = false) public LocalDateTime createdAt = LocalDateTime.now();
}
