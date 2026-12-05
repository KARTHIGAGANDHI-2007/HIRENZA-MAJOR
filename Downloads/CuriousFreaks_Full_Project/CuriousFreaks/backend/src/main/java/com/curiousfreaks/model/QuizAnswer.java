package com.curiousfreaks.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "quiz_answers")
public class QuizAnswer {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @JsonIgnore @ManyToOne(optional = false) @JoinColumn(name = "attempt_id") public QuizAttempt attempt;
    @ManyToOne(optional = false) @JoinColumn(name = "question_id") public Question question;
    public int selectedOption = -1;
    public boolean correct;
}
