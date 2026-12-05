package com.curiousfreaks.service;

import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class GamificationService {
    private final UserRepository users;
    private final AchievementRepository achievements;
    private final UserAchievementRepository earned;
    private final QuizAttemptRepository attempts;
    private final UserProgressRepository progress;
    private final CodingSubmissionRepository submissions;
    private final NoteRepository notes;

    public GamificationService(UserRepository users, AchievementRepository achievements, UserAchievementRepository earned,
                               QuizAttemptRepository attempts, UserProgressRepository progress,
                               CodingSubmissionRepository submissions, NoteRepository notes) {
        this.users = users; this.achievements = achievements; this.earned = earned;
        this.attempts = attempts; this.progress = progress; this.submissions = submissions; this.notes = notes;
    }

    /** Updates the daily learning streak for today's activity. */
    public void touch(User u) {
        LocalDate today = LocalDate.now();
        if (u.lastActiveDate == null || !u.lastActiveDate.equals(today)) {
            if (u.lastActiveDate != null && u.lastActiveDate.plusDays(1).equals(today)) u.streak++;
            else u.streak = 1;
            if (u.streak > u.longestStreak) u.longestStreak = u.streak;
            u.lastActiveDate = today;
            users.save(u);
        }
    }

    /** Adds XP, updates the streak and returns the names of newly earned badges. */
    public List<String> award(User u, int xp) {
        touch(u);
        u.xp += xp;
        users.save(u);
        return checkAchievements(u);
    }

    public static int level(int xp) { return xp / 100 + 1; }

    private List<String> checkAchievements(User u) {
        long quizzes = attempts.countByUser(u);
        long perfect = attempts.countByUserAndPercentageGreaterThanEqual(u, 100.0);
        long topics = progress.countByUser(u);
        long accepted = submissions.countByUserAndStatus(u, "ACCEPTED");
        long noteCount = notes.countByUser(u);
        List<String> names = new ArrayList<>();
        grant(u, "FIRST_QUIZ", quizzes >= 1, names);
        grant(u, "QUIZ_10", quizzes >= 10, names);
        grant(u, "PERFECT_SCORE", perfect >= 1, names);
        grant(u, "TOPICS_10", topics >= 10, names);
        grant(u, "FIRST_CODE", accepted >= 1, names);
        grant(u, "CODE_5", accepted >= 5, names);
        grant(u, "NOTE_TAKER", noteCount >= 1, names);
        grant(u, "STREAK_3", u.streak >= 3, names);
        grant(u, "STREAK_7", u.streak >= 7, names);
        grant(u, "XP_500", u.xp >= 500, names);
        return names;
    }

    private void grant(User u, String code, boolean condition, List<String> names) {
        if (!condition) return;
        achievements.findByCode(code).ifPresent(a -> {
            if (!earned.existsByUserAndAchievement(u, a)) {
                UserAchievement ua = new UserAchievement();
                ua.user = u; ua.achievement = a;
                earned.save(ua);
                names.add(a.name);
            }
        });
    }
}
