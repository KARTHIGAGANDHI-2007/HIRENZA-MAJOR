package com.curiousfreaks.model;

import jakarta.persistence.*;

@Entity
@Table(name = "topics")
public class Topic {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "subject_id") public Subject subject;
    @Column(nullable = false, length = 200) public String title;
    @Column(name = "topic_level", nullable = false, length = 20) public String level = "Beginner";
    @Column(columnDefinition = "TEXT") public String content;
    @Column(columnDefinition = "TEXT") public String codeExample;
    @Column(columnDefinition = "TEXT") public String practiceQuestions;
    public int sortOrder = 0;
}
