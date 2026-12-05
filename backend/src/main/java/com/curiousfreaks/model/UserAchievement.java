package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "user_achievements", uniqueConstraints = @UniqueConstraint(name = "uk_user_achievement", columnNames = {"user_id", "achievement_id"}))
public class UserAchievement {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne(optional = false) @JoinColumn(name = "achievement_id") public Achievement achievement;
    @Column(nullable = false) public LocalDateTime earnedAt = LocalDateTime.now();
}
