package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "user_progress", uniqueConstraints = @UniqueConstraint(name = "uk_progress", columnNames = {"user_id", "topic_id"}))
public class UserProgress {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne(optional = false) @JoinColumn(name = "topic_id") public Topic topic;
    @Column(nullable = false) public LocalDateTime completedAt = LocalDateTime.now();
}
