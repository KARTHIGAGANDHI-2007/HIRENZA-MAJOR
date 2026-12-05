package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.util.List;

@Entity
@Table(name = "questions")
public class Question {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "subject_id") public Subject subject;
    @Column(length = 100) public String topicTag;
    @Column(nullable = false, length = 10) public String difficulty = "Easy";
    @Column(nullable = false, columnDefinition = "TEXT") public String questionText;
    @Column(nullable = false, length = 500) public String optionA;
    @Column(nullable = false, length = 500) public String optionB;
    @Column(nullable = false, length = 500) public String optionC;
    @Column(nullable = false, length = 500) public String optionD;
    public int correctOption = 0;
    @Column(columnDefinition = "TEXT") public String explanation;

    public List<String> options() { return List.of(optionA, optionB, optionC, optionD); }
}
