package com.curiousfreaks.service;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;

@Service
public class DashboardService {
    private final QuizAttemptRepository attempts;
    private final QuizAnswerRepository answers;
    private final UserProgressRepository progress;
    private final CodingSubmissionRepository submissions;
    private final TopicRepository topics;
    private final SubjectRepository subjects;
    private final UserAchievementRepository earned;
    private final AchievementRepository achievements;

    public DashboardService(QuizAttemptRepository attempts, QuizAnswerRepository answers, UserProgressRepository progress,
                            CodingSubmissionRepository submissions, TopicRepository topics, SubjectRepository subjects,
                            UserAchievementRepository earned, AchievementRepository achievements) {
        this.attempts = attempts; this.answers = answers; this.progress = progress; this.submissions = submissions;
        this.topics = topics; this.subjects = subjects; this.earned = earned; this.achievements = achievements;
    }

    public Map<String, Object> build(User u) {
        List<QuizAttempt> quizList = attempts.findByUserOrderByCreatedAtDesc(u);
        List<UserProgress> doneList = progress.findByUserOrderByCompletedAtDesc(u);
        List<CodingSubmission> subList = submissions.findByUserOrderByCreatedAtDesc(u);

        double avg = quizList.stream().mapToDouble(a -> a.percentage).average().orElse(0);
        long solved = subList.stream().filter(s -> "ACCEPTED".equals(s.status) && s.problem != null)
                .map(s -> s.problem.id).distinct().count();
        long quizSeconds = quizList.stream().mapToLong(a -> a.timeTakenSeconds).sum();
        double hours = Math.round((quizSeconds + doneList.size() * 600L) / 360.0) / 10.0;

        // subject averages
        Map<String, List<Double>> bySubject = new LinkedHashMap<>();
        for (QuizAttempt a : quizList) {
            if (a.subject != null) bySubject.computeIfAbsent(a.subject.name, k -> new ArrayList<>()).add(a.percentage);
        }
        List<Map<String, Object>> subjectPerf = new ArrayList<>();
        bySubject.forEach((name, list) -> subjectPerf.add(Util.map("subject", name,
                "average", Math.round(list.stream().mapToDouble(d -> d).average().orElse(0) * 10) / 10.0, "attempts", list.size())));
        List<Map<String, Object>> weakSubjects = subjectPerf.stream().filter(m -> (double) m.get("average") < 60).toList();
        List<Map<String, Object>> strongSubjects = subjectPerf.stream().filter(m -> (double) m.get("average") >= 75).toList();

        // topic level accuracy
        List<Map<String, Object>> weakTopics = new ArrayList<>();
        for (Object[] row : answers.topicStats(u.id)) {
            String subj = String.valueOf(row[0]);
            String tag = row[1] == null ? "" : String.valueOf(row[1]);
            long total = ((Number) row[2]).longValue();
            long ok = row[3] == null ? 0 : ((Number) row[3]).longValue();
            double acc = total == 0 ? 0 : Math.round(ok * 1000.0 / total) / 10.0;
            if (!tag.isBlank() && acc < 60) weakTopics.add(Util.map("subject", subj, "topic", tag, "accuracy", acc, "answered", total));
        }
        weakTopics.sort(Comparator.comparingDouble(m -> (double) m.get("accuracy")));
        if (weakTopics.size() > 8) weakTopics = new ArrayList<>(weakTopics.subList(0, 8));

        // recommended + continue learning
        Set<Long> doneIds = doneList.stream().map(p -> p.topic.id).collect(Collectors.toSet());
        List<Subject> subjectList = subjects.findAllByOrderByDisplayOrderAsc();
        Map<Long, List<Topic>> topicsBySubject = new LinkedHashMap<>();
        for (Subject s : subjectList) topicsBySubject.put(s.id, topics.findBySubjectOrderBySortOrderAsc(s));

        LinkedHashMap<Long, Topic> recommended = new LinkedHashMap<>();
        for (Map<String, Object> w : weakTopics) {
            String tag = String.valueOf(w.get("topic")).toLowerCase(Locale.ROOT);
            for (Subject s : subjectList) {
                if (!s.name.equals(w.get("subject"))) continue;
                for (Topic t : topicsBySubject.get(s.id)) {
                    String title = t.title.toLowerCase(Locale.ROOT);
                    if (!doneIds.contains(t.id) && (title.contains(tag) || tag.contains(title))) { recommended.putIfAbsent(t.id, t); break; }
                }
            }
        }
        for (Map<String, Object> w : weakSubjects) {
            for (Subject s : subjectList) {
                if (!s.name.equals(w.get("subject"))) continue;
                topicsBySubject.get(s.id).stream().filter(t -> !doneIds.contains(t.id)).limit(2).forEach(t -> recommended.putIfAbsent(t.id, t));
            }
        }
        for (Subject s : subjectList) {
            if (recommended.size() >= 8) break;
            topicsBySubject.get(s.id).stream().filter(t -> !doneIds.contains(t.id)).findFirst().ifPresent(t -> recommended.putIfAbsent(t.id, t));
        }
        List<Map<String, Object>> continueList = new ArrayList<>();
        for (Subject s : subjectList) {
            List<Topic> ts = topicsBySubject.get(s.id);
            boolean started = ts.stream().anyMatch(t -> doneIds.contains(t.id));
            if (!started) continue;
            ts.stream().filter(t -> !doneIds.contains(t.id)).findFirst().ifPresent(t -> continueList.add(topicCard(t)));
        }

        // recent activity
        List<Map<String, Object>> activity = new ArrayList<>();
        quizList.stream().limit(5).forEach(a -> activity.add(Util.map("type", "quiz", "time", a.createdAt,
                "text", "Quiz: " + a.title + " - " + Math.round(a.percentage) + "%")));
        doneList.stream().limit(5).forEach(p -> activity.add(Util.map("type", "topic", "time", p.completedAt,
                "text", "Completed topic: " + p.topic.title)));
        subList.stream().limit(5).forEach(s -> activity.add(Util.map("type", "code", "time", s.createdAt,
                "text", "Code submission (" + s.language + "): " + (s.problem == null ? "playground" : s.problem.title) + " - " + s.status)));
        activity.sort((x, y) -> ((LocalDateTime) y.get("time")).compareTo((LocalDateTime) x.get("time")));
        List<Map<String, Object>> recent = activity.size() > 8 ? activity.subList(0, 8) : activity;

        // charts
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd MMM");
        List<QuizAttempt> lastTen = new ArrayList<>(quizList.subList(0, Math.min(10, quizList.size())));
        Collections.reverse(lastTen);
        List<String> trendLabels = lastTen.stream().map(a -> a.createdAt.format(fmt)).toList();
        List<Double> trendValues = lastTen.stream().map(a -> Math.round(a.percentage * 10) / 10.0).toList();
        List<String> dayLabels = new ArrayList<>();
        List<Long> dayCounts = new ArrayList<>();
        for (int i = 6; i >= 0; i--) {
            LocalDate d = LocalDate.now().minusDays(i);
            dayLabels.add(d.format(fmt));
            long c = quizList.stream().filter(a -> a.createdAt.toLocalDate().equals(d)).count()
                    + doneList.stream().filter(p -> p.completedAt.toLocalDate().equals(d)).count()
                    + subList.stream().filter(s -> s.createdAt.toLocalDate().equals(d)).count();
            dayCounts.add(c);
        }

        List<Map<String, Object>> badges = earned.findByUser(u).stream().map(ua -> Util.map("code", ua.achievement.code,
                "name", ua.achievement.name, "description", ua.achievement.description, "icon", ua.achievement.icon, "earnedAt", ua.earnedAt)).toList();
        List<Map<String, Object>> allBadges = achievements.findAll().stream().map(a -> Util.map("code", a.code, "name", a.name,
                "description", a.description, "icon", a.icon)).toList();

        return Util.map(
                "name", u.name, "email", u.email,
                "quizzesAttempted", quizList.size(), "averageScore", Math.round(avg * 10) / 10.0,
                "codingSolved", solved, "learningHours", hours, "completedTopics", doneList.size(),
                "totalTopics", topicsBySubject.values().stream().mapToInt(List::size).sum(),
                "streak", u.streak, "longestStreak", u.longestStreak,
                "xp", u.xp, "level", GamificationService.level(u.xp), "levelProgress", u.xp % 100,
                "weakSubjects", weakSubjects, "strongSubjects", strongSubjects, "weakTopics", weakTopics,
                "subjectPerformance", subjectPerf,
                "recommendedTopics", recommended.values().stream().limit(8).map(this::topicCard).toList(),
                "continueTopics", continueList,
                "recentActivity", recent, "badges", badges, "allBadges", allBadges,
                "charts", Util.map("trendLabels", trendLabels, "trendValues", trendValues,
                        "activityLabels", dayLabels, "activityCounts", dayCounts));
    }

    public Map<String, Object> topicCard(Topic t) {
        return Util.map("id", t.id, "title", t.title, "level", t.level, "subjectName", t.subject.name,
                "subjectSlug", t.subject.slug, "icon", t.subject.icon);
    }
}
