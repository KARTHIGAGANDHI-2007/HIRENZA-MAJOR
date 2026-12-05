package com.curiousfreaks.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "notes")
public class Note {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) public Long id;
    @ManyToOne(optional = false) @JoinColumn(name = "user_id") public User user;
    @ManyToOne @JoinColumn(name = "topic_id") public Topic topic;
    @Column(nullable = false, length = 200) public String title;
    @Column(columnDefinition = "TEXT") public String content;
    @Column(nullable = false) public LocalDateTime updatedAt = LocalDateTime.now();
}
