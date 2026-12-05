package com.curiousfreaks.model;

import jakarta.persistence.*;

@Entity
@Table(name = "interview_questions")
public class InterviewQuestion {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false, length = 40) public String category;
    @Column(nullable = false, columnDefinition = "TEXT") public String question;
    @Column(columnDefinition = "TEXT") public String sampleAnswer;
}
