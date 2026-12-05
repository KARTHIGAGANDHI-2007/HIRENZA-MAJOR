package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.service.ChallengeService;
import com.curiousfreaks.service.DashboardService;
import com.curiousfreaks.service.GamificationService;
import com.curiousfreaks.service.ReportService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/** Dashboard, leaderboard, challenges, study planner, placement tracker, interview questions and PDF report. */
@RestController
@RequestMapping("/api")
public class PlatformController {
    public record PlanBody(@NotNull(message = "Date is required") LocalDate planDate, @NotBlank(message = "Task is required") @Size(max = 300) String task) {}
    public record TrackerBody(@NotBlank(message = "Company is required") @Size(max = 100) String company,
                              @NotBlank String status, @Min(0) @Max(100) Integer progress, @Size(max = 5000) String notes) {}
    public record AnswerBody(@NotNull Integer selected) {}

    private static final Set<String> STATUSES = Set.of("Not Started", "Preparing", "Applied", "Test Cleared", "Interview", "Offer", "Rejected");

    private final CurrentUser current;
    private final DashboardService dashboard;
    private final UserRepository users;
    private final ChallengeService challenges;
    private final StudyPlanRepository plans;
    private final PlacementTrackerRepository tracker;
    private final InterviewQuestionRepository interview;
    private final ReportService reports;
    private final QuizAttemptRepository attempts;

    public PlatformController(CurrentUser current, DashboardService dashboard, UserRepository users, ChallengeService challenges,
                              StudyPlanRepository plans, PlacementTrackerRepository tracker, InterviewQuestionRepository interview,
                              ReportService reports, QuizAttemptRepository attempts) {
        this.current = current; this.dashboard = dashboard; this.users = users; this.challenges = challenges;
        this.plans = plans; this.tracker = tracker; this.interview = interview; this.reports = reports; this.attempts = attempts;
    }

    @GetMapping("/dashboard")
    public Map<String, Object> dashboard() { return dashboard.build(current.get()); }

    @GetMapping("/leaderboard")
    public List<Map<String, Object>> leaderboard() {
        List<Map<String, Object>> out = new ArrayList<>();
        int rank = 1;
        for (User u : users.findTop20ByRoleOrderByXpDesc("STUDENT")) {
            out.add(Util.map("rank", rank++, "name", u.name, "xp", u.xp, "level", GamificationService.level(u.xp), "streak", u.streak));
        }
        return out;
    }

    @GetMapping("/challenges")
    public List<Map<String, Object>> challengeList() { return challenges.list(current.optional()); }

    @PostMapping("/challenges/{id}/answer")
    public Map<String, Object> answerChallenge(@PathVariable Long id, @Valid @RequestBody AnswerBody body) {
        return challenges.answer(current.get(), id, body.selected());
    }

    // ---- study planner ----
    private Map<String, Object> planMap(StudyPlan p) { return Util.map("id", p.id, "planDate", p.planDate, "task", p.task, "done", p.done); }

    @GetMapping("/planner")
    public List<Map<String, Object>> planner() {
        return plans.findByUserAndPlanDateGreaterThanEqualOrderByPlanDateAsc(current.get(), LocalDate.now().minusDays(7)).stream().map(this::planMap).toList();
    }

    @PostMapping("/planner")
    public Map<String, Object> addPlan(@Valid @RequestBody PlanBody body) {
        StudyPlan p = new StudyPlan();
        p.user = current.get(); p.planDate = body.planDate(); p.task = body.task().trim();
        return planMap(plans.save(p));
    }

    @PostMapping("/planner/auto")
    public List<Map<String, Object>> autoPlan() {
        User u = current.get();
        List<?> rec = (List<?>) dashboard.build(u).get("recommendedTopics");
        List<Map<String, Object>> created = new ArrayList<>();
        int day = 0;
        for (Object o : rec) {
            if (day >= 7) break;
            Map<?, ?> t = (Map<?, ?>) o;
            StudyPlan p = new StudyPlan();
            p.user = u; p.planDate = LocalDate.now().plusDays(day);
            p.task = "Study: " + t.get("title") + " (" + t.get("subjectName") + ") and take a 10-question quiz";
            created.add(planMap(plans.save(p)));
            day++;
        }
        if (created.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "No pending topics to schedule. You have completed everything available.");
        return created;
    }

    @PutMapping("/planner/{id}/toggle")
    public Map<String, Object> togglePlan(@PathVariable Long id) {
        StudyPlan p = ownPlan(id);
        p.done = !p.done;
        return planMap(plans.save(p));
    }

    @DeleteMapping("/planner/{id}")
    public Map<String, Object> deletePlan(@PathVariable Long id) {
        plans.delete(ownPlan(id));
        return Util.map("deleted", true);
    }

    private StudyPlan ownPlan(Long id) {
        StudyPlan p = plans.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Plan item not found"));
        if (!p.user.id.equals(current.get().id)) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Not your plan item.");
        return p;
    }

    // ---- placement tracker ----
    private Map<String, Object> trackerMap(PlacementTracker t) {
        return Util.map("id", t.id, "company", t.company, "status", t.status, "progress", t.progress, "notes", t.notes, "updatedAt", t.updatedAt);
    }

    @GetMapping("/tracker")
    public List<Map<String, Object>> trackerList() {
        return tracker.findByUserOrderByUpdatedAtDesc(current.get()).stream().map(this::trackerMap).toList();
    }

    @PostMapping("/tracker")
    public Map<String, Object> addTracker(@Valid @RequestBody TrackerBody body) {
        PlacementTracker t = new PlacementTracker();
        t.user = current.get();
        applyTracker(t, body);
        return trackerMap(tracker.save(t));
    }

    @PutMapping("/tracker/{id}")
    public Map<String, Object> updateTracker(@PathVariable Long id, @Valid @RequestBody TrackerBody body) {
        PlacementTracker t = ownTracker(id);
        applyTracker(t, body);
        return trackerMap(tracker.save(t));
    }

    @DeleteMapping("/tracker/{id}")
    public Map<String, Object> deleteTracker(@PathVariable Long id) {
        tracker.delete(ownTracker(id));
        return Util.map("deleted", true);
    }

    private void applyTracker(PlacementTracker t, TrackerBody b) {
        if (!STATUSES.contains(b.status())) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid status.");
        t.company = b.company().trim(); t.status = b.status();
        t.progress = b.progress() == null ? 0 : b.progress();
        t.notes = b.notes(); t.updatedAt = LocalDateTime.now();
    }

    private PlacementTracker ownTracker(Long id) {
        PlacementTracker t = tracker.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Tracker entry not found"));
        if (!t.user.id.equals(current.get().id)) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Not your entry.");
        return t;
    }

    // ---- interview questions (public) ----
    @GetMapping("/interview")
    public List<InterviewQuestion> interviewQuestions(@RequestParam(required = false) String category) {
        List<InterviewQuestion> list = category == null || category.isBlank() ? interview.findAll() : interview.findByCategory(category);
        return list;
    }

    // ---- PDF report ----
    @GetMapping("/reports/performance")
    public ResponseEntity<byte[]> report() {
        User u = current.get();
        Map<String, Object> d = dashboard.build(u);
        List<String> lines = new ArrayList<>();
        lines.add("CURIOUSFREAKS - PERFORMANCE REPORT");
        lines.add("Student: " + u.name + " (" + u.email + ")");
        lines.add("Generated on: " + LocalDate.now());
        lines.add("");
        lines.add("SUMMARY");
        lines.add("Level " + d.get("level") + " | XP " + d.get("xp") + " | Current streak " + d.get("streak") + " days | Longest streak " + d.get("longestStreak") + " days");
        lines.add("Quizzes attempted: " + d.get("quizzesAttempted") + " | Average score: " + d.get("averageScore") + "%");
        lines.add("Topics completed: " + d.get("completedTopics") + " of " + d.get("totalTopics") + " | Coding problems solved: " + d.get("codingSolved"));
        lines.add("Estimated learning hours: " + d.get("learningHours"));
        lines.add("");
        lines.add("SUBJECT PERFORMANCE (average quiz score)");
        for (Object o : (List<?>) d.get("subjectPerformance")) {
            Map<?, ?> m = (Map<?, ?>) o;
            lines.add("- " + m.get("subject") + ": " + m.get("average") + "% over " + m.get("attempts") + " attempt(s)");
        }
        lines.add("");
        lines.add("TOPICS NEEDING PRACTICE");
        List<?> weak = (List<?>) d.get("weakTopics");
        if (weak.isEmpty()) lines.add("- None detected yet. Take more quizzes to get topic-level insights.");
        for (Object o : weak) {
            Map<?, ?> m = (Map<?, ?>) o;
            lines.add("- " + m.get("subject") + " / " + m.get("topic") + ": " + m.get("accuracy") + "% accuracy (" + m.get("answered") + " answers)");
        }
        lines.add("");
        lines.add("RECENT QUIZ ATTEMPTS");
        attempts.findByUserOrderByCreatedAtDesc(u).stream().limit(10).forEach(a ->
                lines.add("- " + a.createdAt.toLocalDate() + "  " + a.title + "  " + a.correctCount + "/" + a.totalQuestions + " (" + Math.round(a.percentage) + "%)"));
        byte[] pdf = reports.build(lines);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"CuriousFreaks_Report.pdf\"")
                .contentType(MediaType.APPLICATION_PDF).body(pdf);
    }
}
