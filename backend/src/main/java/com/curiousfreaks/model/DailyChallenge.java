package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "daily_challenges")
public class DailyChallenge {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false) public LocalDate challengeDate;
    @Column(nullable = false, length = 20) public String type;
    @ManyToOne @JoinColumn(name = "question_id") public Question question;
    @ManyToOne @JoinColumn(name = "problem_id") public CodingProblem problem;
    public int xpReward = 30;
}
