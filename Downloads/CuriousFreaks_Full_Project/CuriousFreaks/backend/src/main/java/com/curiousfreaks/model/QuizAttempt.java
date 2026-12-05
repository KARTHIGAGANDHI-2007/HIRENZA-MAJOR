package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "quiz_attempts")
public class QuizAttempt {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne @JoinColumn(name = "subject_id") public Subject subject;
    @Column(length = 150) public String title;
    @Column(length = 10) public String difficulty;
    public int totalQuestions;
    public int correctCount;
    public int score;
    public double percentage;
    public long timeTakenSeconds;
    @Column(nullable = false) public LocalDateTime createdAt = LocalDateTime.now();
}
