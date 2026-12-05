package com.curiousfreaks.repository;

import com.curiousfreaks.model.ChallengeCompletion;
import com.curiousfreaks.model.DailyChallenge;
import com.curiousfreaks.model.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ChallengeCompletionRepository extends JpaRepository<ChallengeCompletion, Long> {
    boolean existsByUserAndChallenge(User user, DailyChallenge challenge);
}
