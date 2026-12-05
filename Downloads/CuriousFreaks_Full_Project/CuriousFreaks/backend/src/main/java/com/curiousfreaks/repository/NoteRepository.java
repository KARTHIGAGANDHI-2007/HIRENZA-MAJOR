package com.curiousfreaks.repository;

import com.curiousfreaks.model.Note;
import com.curiousfreaks.model.Topic;
import com.curiousfreaks.model.User;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface NoteRepository extends JpaRepository<Note, Long> {
    List<Note> findByUserOrderByUpdatedAtDesc(User user);
    long countByUser(User user);
    void deleteByTopic(Topic topic);
}
