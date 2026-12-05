package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "coding_submissions")
public class CodingSubmission {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne @JoinColumn(name = "problem_id") public CodingProblem problem;
    @Column(nullable = false, length = 20) public String language;
    @Column(columnDefinition = "TEXT") public String code;
    @Column(nullable = false, length = 30) public String status;
    @Column(columnDefinition = "TEXT") public String output;
    @Column(nullable = false) public LocalDateTime createdAt = LocalDateTime.now();
}
