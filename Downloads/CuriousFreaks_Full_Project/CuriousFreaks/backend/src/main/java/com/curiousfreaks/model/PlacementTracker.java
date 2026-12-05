package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "placement_tracker")
public class PlacementTracker {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @Column(nullable = false, length = 100) public String company;
    @Column(nullable = false, length = 30) public String status = "Preparing";
    public int progress = 0;
    @Column(columnDefinition = "TEXT") public String notes;
    @Column(nullable = false) public LocalDateTime updatedAt = LocalDateTime.now();
}
