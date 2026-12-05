package com.curiousfreaks.repository;

import com.curiousfreaks.model.Topic;
import com.curiousfreaks.model.User;
import com.curiousfreaks.model.UserProgress;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserProgressRepository extends JpaRepository<UserProgress, Long> {
    List<UserProgress> findByUserOrderByCompletedAtDesc(User user);
    Optional<UserProgress> findByUserAndTopic(User user, Topic topic);
    long countByUser(User user);
    void deleteByTopic(Topic topic);
}
