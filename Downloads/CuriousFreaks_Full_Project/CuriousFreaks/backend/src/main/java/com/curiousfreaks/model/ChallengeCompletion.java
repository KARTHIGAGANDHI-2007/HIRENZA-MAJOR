package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "challenge_completions", uniqueConstraints = @UniqueConstraint(name = "uk_challenge_completion", columnNames = {"user_id", "challenge_id"}))
public class ChallengeCompletion {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne(optional = false) @JoinColumn(name = "challenge_id") public DailyChallenge challenge;
    @Column(nullable = false) public LocalDateTime completedAt = LocalDateTime.now();
}
