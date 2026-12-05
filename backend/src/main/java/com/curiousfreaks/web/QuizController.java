package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.service.GamificationService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/quiz")
public class QuizController {
    public record AnswerItem(Long questionId, Integer selected) {}
    public record SubmitRequest(Long subjectId, String difficulty, String title, Long timeTakenSeconds,
                                @NotEmpty(message = "No answers submitted") List<AnswerItem> answers) {}

    private final QuestionRepository questions;
    private final SubjectRepository subjects;
    private final QuizAttemptRepository attempts;
    private final QuizAnswerRepository answerRepo;
    private final CurrentUser current;
    private final GamificationService game;

    public QuizController(QuestionRepository questions, SubjectRepository subjects, QuizAttemptRepository attempts,
                          QuizAnswerRepository answerRepo, CurrentUser current, GamificationService game) {
        this.questions = questions; this.subjects = subjects; this.attempts = attempts;
        this.answerRepo = answerRepo; this.current = current; this.game = game;
    }

    @GetMapping("/questions")
    public List<Map<String, Object>> getQuestions(@RequestParam(required = false) Long subjectId,
                                                  @RequestParam(required = false) String difficulty,
                                                  @RequestParam(defaultValue = "10") int count) {
        current.get();
        int n = Math.max(1, Math.min(count, 50));
        boolean anyDifficulty = difficulty == null || difficulty.isBlank() || difficulty.equalsIgnoreCase("Mixed");
        List<Question> pool = questions.findAll().stream()
                .filter(q -> subjectId == null || subjectId <= 0 || q.subject.id.equals(subjectId))
                .filter(q -> anyDifficulty || q.difficulty.equalsIgnoreCase(difficulty))
                .collect(Collectors.toCollection(ArrayList::new));
        if (pool.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "No questions are available for this selection. Try another difficulty or subject.");
        Collections.shuffle(pool);
        return pool.stream().limit(n).map(q -> Util.map("id", q.id, "subject", q.subject.name, "topic", q.topicTag,
                "difficulty", q.difficulty, "question", q.questionText, "options", q.options())).toList();
    }

    @PostMapping("/submit")
    @Transactional
    public Map<String, Object> submit(@Valid @RequestBody SubmitRequest req) {
        User u = current.get();
        List<Long> ids = req.answers().stream().map(AnswerItem::questionId).filter(Objects::nonNull).toList();
        Map<Long, Question> qmap = new HashMap<>();
        for (Question q : questions.findAllById(ids)) qmap.put(q.id, q);
        if (qmap.isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "No valid questions were submitted.");

        List<QuizAnswer> rows = new ArrayList<>();
        Set<Long> seen = new HashSet<>();
        int correct = 0, attempted = 0;
        for (AnswerItem a : req.answers()) {
            if (a.questionId() == null) continue;
            Question q = qmap.get(a.questionId());
            if (q == null || !seen.add(q.id)) continue;
            int sel = a.selected() == null ? -1 : a.selected();
            if (sel < -1 || sel > 3) sel = -1;
            boolean ok = sel == q.correctOption;
            if (sel >= 0) attempted++;
            if (ok) correct++;
            QuizAnswer qa = new QuizAnswer();
            qa.question = q; qa.selectedOption = sel; qa.correct = ok;
            rows.add(qa);
        }
        int total = rows.size();
        double pct = total == 0 ? 0 : Math.round(correct * 1000.0 / total) / 10.0;

        QuizAttempt at = new QuizAttempt();
        at.user = u;
        at.subject = req.subjectId() != null && req.subjectId() > 0 ? subjects.findById(req.subjectId()).orElse(null) : null;
        String title = req.title() == null || req.title().isBlank() ? (at.subject == null ? "Mock Test" : at.subject.name + " Quiz") : req.title();
        at.title = title.length() > 150 ? title.substring(0, 150) : title;
        at.difficulty = req.difficulty() == null || req.difficulty().isBlank() ? "Mixed" : req.difficulty();
        if (at.difficulty.length() > 10) at.difficulty = at.difficulty.substring(0, 10);
        at.totalQuestions = total; at.correctCount = correct; at.score = correct; at.percentage = pct;
        at.timeTakenSeconds = Math.max(0, Math.min(req.timeTakenSeconds() == null ? 0 : req.timeTakenSeconds(), 24 * 3600));
        attempts.save(at);
        for (QuizAnswer qa : rows) qa.attempt = at;
        answerRepo.saveAll(rows);

        int xp = correct * 5 + (pct >= 80 ? 20 : 5);
        List<String> badges = game.award(u, xp);

        Map<String, Object> result = summary(at, rows);
        result.put("attempted", attempted);
        result.put("wrong", attempted - correct);
        result.put("unanswered", total - attempted);
        result.put("accuracy", attempted == 0 ? 0 : Math.round(correct * 1000.0 / attempted) / 10.0);
        result.put("xpEarned", xp);
        result.put("newBadges", badges);
        return result;
    }

    @GetMapping("/attempts")
    public List<Map<String, Object>> myAttempts() {
        return attempts.findByUserOrderByCreatedAtDesc(current.get()).stream().map(a -> Util.map("id", a.id, "title", a.title,
                "difficulty", a.difficulty, "total", a.totalQuestions, "correct", a.correctCount, "percentage", a.percentage,
                "timeTaken", a.timeTakenSeconds, "createdAt", a.createdAt)).toList();
    }

    @GetMapping("/attempts/{id}")
    public Map<String, Object> attempt(@PathVariable Long id) {
        User u = current.get();
        QuizAttempt a = attempts.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Attempt not found"));
        if (!a.user.id.equals(u.id) && !"ADMIN".equals(u.role)) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "This attempt belongs to another user.");
        return summary(a, answerRepo.findByAttempt(a));
    }

    private Map<String, Object> summary(QuizAttempt a, List<QuizAnswer> rows) {
        List<Map<String, Object>> review = rows.stream().map(r -> Util.map("question", r.question.questionText,
                "options", r.question.options(), "selected", r.selectedOption, "correctOption", r.question.correctOption,
                "isCorrect", r.correct, "explanation", r.question.explanation, "topic", r.question.topicTag,
                "subject", r.question.subject.name)).toList();
        return Util.map("attemptId", a.id, "title", a.title, "difficulty", a.difficulty, "total", a.totalQuestions,
                "correct", a.correctCount, "marks", a.score, "percentage", a.percentage, "timeTaken", a.timeTakenSeconds,
                "createdAt", a.createdAt, "review", review);
    }
}
