package com.curiousfreaks.model;

import jakarta.persistence.*;

@Entity
@Table(name = "subjects", uniqueConstraints = @UniqueConstraint(name = "uk_subjects_slug", columnNames = "slug"))
public class Subject {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @Column(nullable = false, length = 60) public String slug;
    @Column(nullable = false, length = 100) public String name;
    @Column(length = 500) public String description;
    @Column(length = 20) public String icon;
    @Column(length = 40) public String category;
    public int displayOrder = 0;
}
