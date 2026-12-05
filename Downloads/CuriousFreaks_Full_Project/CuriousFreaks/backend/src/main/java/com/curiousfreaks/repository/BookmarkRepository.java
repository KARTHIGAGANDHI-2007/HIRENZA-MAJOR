package com.curiousfreaks.repository;

import com.curiousfreaks.model.Bookmark;
import com.curiousfreaks.model.Topic;
import com.curiousfreaks.model.User;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface BookmarkRepository extends JpaRepository<Bookmark, Long> {
    List<Bookmark> findByUserOrderByCreatedAtDesc(User user);
    Optional<Bookmark> findByUserAndTopic(User user, Topic topic);
    void deleteByTopic(Topic topic);
}
