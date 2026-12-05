package com.curiousfreaks.repository;

import com.curiousfreaks.model.Achievement;
import com.curiousfreaks.model.User;
import com.curiousfreaks.model.UserAchievement;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserAchievementRepository extends JpaRepository<UserAchievement, Long> {
    List<UserAchievement> findByUser(User user);
    boolean existsByUserAndAchievement(User user, Achievement achievement);
}
