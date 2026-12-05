package com.curiousfreaks.repository;

import com.curiousfreaks.model.QuizAttempt;
import com.curiousfreaks.model.User;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface QuizAttemptRepository extends JpaRepository<QuizAttempt, Long> {
    List<QuizAttempt> findByUserOrderByCreatedAtDesc(User user);
    long countByUser(User user);
    long countByUserAndPercentageGreaterThanEqual(User user, double percentage);
    List<QuizAttempt> findTop100ByOrderByCreatedAtDesc();
}
