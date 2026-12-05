package com.curiousfreaks.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

@Entity
@Table(name = "coding_problems")
public class CodingProblem {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false, length = 200) public String title;
    @Column(nullable = false, columnDefinition = "TEXT") public String description;
    @Column(nullable = false, length = 10) public String difficulty = "Easy";
    @Column(columnDefinition = "TEXT") public String starterCode;
    @Column(columnDefinition = "TEXT") public String sampleInput;
    @Column(columnDefinition = "TEXT") public String sampleOutput;
    /** JSON array: [{"input":"...","output":"..."}] - hidden from API responses. */
    @JsonIgnore @Column(columnDefinition = "TEXT") public String testCases;
}
