package com.curiousfreaks.model;

import jakarta.persistence.*;

@Entity
@Table(name = "achievements", uniqueConstraints = @UniqueConstraint(name = "uk_achievement_code", columnNames = "code"))
public class Achievement {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false, length = 40) public String code;
    @Column(nullable = false, length = 100) public String name;
    @Column(length = 300) public String description;
    @Column(length = 20) public String icon;
}
