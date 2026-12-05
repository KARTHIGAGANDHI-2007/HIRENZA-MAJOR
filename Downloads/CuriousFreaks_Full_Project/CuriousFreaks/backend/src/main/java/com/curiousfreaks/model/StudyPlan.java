package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "study_plans")
public class StudyPlan {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @Column(nullable = false) public LocalDate planDate;
    @Column(nullable = false, length = 300) public String task;
    public boolean done = false;
}
