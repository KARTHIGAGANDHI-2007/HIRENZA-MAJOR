package com.curiousfreaks.repository;

import com.curiousfreaks.model.DailyChallenge;
import java.time.LocalDate;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DailyChallengeRepository extends JpaRepository<DailyChallenge, Long> {
    List<DailyChallenge> findByChallengeDateAndType(LocalDate date, String type);
}
