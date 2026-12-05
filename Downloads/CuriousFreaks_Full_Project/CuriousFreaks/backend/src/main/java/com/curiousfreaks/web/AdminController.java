package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.curiousfreaks.service.DashboardService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/** All endpoints here require the ADMIN role (enforced in SecurityConfig). */
@RestController
@RequestMapping("/api/admin")
public class AdminController {
    public record SubjectBody(@NotBlank(message = "Slug is required") @Pattern(regexp = "^[a-z0-9-]{2,60}$", message = "Slug: lowercase letters, digits and hyphens only") String slug,
                              @NotBlank(message = "Name is required") @Size(max = 100) String name, @Size(max = 500) String description,
                              @Size(max = 20) String icon, @Size(max = 40) String category, Integer displayOrder) {}
    public record TopicBody(@NotNull(message = "Subject is required") Long subjectId, @NotBlank(message = "Title is required") @Size(max = 200) String title,
                            @NotBlank(message = "Level is required") String level, String content, String codeExample, String practiceQuestions, Integer sortOrder) {}
    public record QuestionBody(@NotNull(message = "Subject is required") Long subjectId, @Size(max = 100) String topicTag,
                               @NotBlank(message = "Difficulty is required") String difficulty, @NotBlank(message = "Question is required") String questionText,
                               @NotBlank(message = "Option A is required") @Size(max = 500) String optionA, @NotBlank(message = "Option B is required") @Size(max = 500) String optionB,
                               @NotBlank(message = "Option C is required") @Size(max = 500) String optionC, @NotBlank(message = "Option D is required") @Size(max = 500) String optionD,
                               @NotNull(message = "Correct option is required") @Min(0) @Max(3) Integer correctOption, String explanation) {}

    private static final Set<String> LEVELS = Set.of("Beginner", "Intermediate", "Advanced");
    private static final Set<String> DIFFS = Set.of("Easy", "Medium", "Hard");

    private final UserRepository users;
    private final SubjectRepository subjects;
    private final TopicRepository topics;
    private final QuestionRepository questions;
    private final QuizAttemptRepository attempts;
    private final QuizAnswerRepository answers;
    private final BookmarkRepository bookmarks;
    private final NoteRepository notes;
    private final UserProgressRepository progress;
    private final DashboardService dashboard;

    public AdminController(UserRepository users, SubjectRepository subjects, TopicRepository topics, QuestionRepository questions,
                           QuizAttemptRepository attempts, QuizAnswerRepository answers, BookmarkRepository bookmarks,
                           NoteRepository notes, UserProgressRepository progress, DashboardService dashboard) {
        this.users = users; this.subjects = subjects; this.topics = topics; this.questions = questions; this.attempts = attempts;
        this.answers = answers; this.bookmarks = bookmarks; this.notes = notes; this.progress = progress; this.dashboard = dashboard;
    }

    private static ResponseStatusException bad(String msg) { return new ResponseStatusException(HttpStatus.BAD_REQUEST, msg); }
    private static ResponseStatusException missing(String what) { return new ResponseStatusException(HttpStatus.NOT_FOUND, what + " not found"); }

    // ---- students ----
    @GetMapping("/students")
    public List<Map<String, Object>> students() {
        return users.findByRoleOrderByCreatedAtDesc("STUDENT").stream().map(u -> {
            List<QuizAttempt> list = attempts.findByUserOrderByCreatedAtDesc(u);
            double avg = list.stream().mapToDouble(a -> a.percentage).average().orElse(0);
            return Util.map("id", u.id, "name", u.name, "email", u.email, "xp", u.xp, "streak", u.streak, "quizzes", list.size(),
                    "averageScore", Math.round(avg * 10) / 10.0, "joined", u.createdAt);
        }).toList();
    }

    @GetMapping("/students/{id}/performance")
    public Map<String, Object> performance(@PathVariable Long id) {
        return dashboard.build(users.findById(id).orElseThrow(() -> missing("Student")));
    }

    // ---- subjects ----
    @PostMapping("/subjects")
    public Subject createSubject(@Valid @RequestBody SubjectBody b) {
        if (subjects.findBySlug(b.slug()).isPresent()) throw new ResponseStatusException(HttpStatus.CONFLICT, "A subject with this slug already exists.");
        Subject s = new Subject();
        applySubject(s, b);
        return subjects.save(s);
    }

    @PutMapping("/subjects/{id}")
    public Subject updateSubject(@PathVariable Long id, @Valid @RequestBody SubjectBody b) {
        Subject s = subjects.findById(id).orElseThrow(() -> missing("Subject"));
        Optional<Subject> other = subjects.findBySlug(b.slug());
        if (other.isPresent() && !other.get().id.equals(id)) throw new ResponseStatusException(HttpStatus.CONFLICT, "A subject with this slug already exists.");
        applySubject(s, b);
        return subjects.save(s);
    }

    @DeleteMapping("/subjects/{id}")
    public Map<String, Object> deleteSubject(@PathVariable Long id) {
        Subject s = subjects.findById(id).orElseThrow(() -> missing("Subject"));
        if (topics.countBySubject(s) > 0 || questions.countBySubject(s) > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Delete this subject's topics and questions first.");
        }
        subjects.delete(s);
        return Util.map("deleted", true);
    }

    private void applySubject(Subject s, SubjectBody b) {
        s.slug = b.slug(); s.name = b.name().trim(); s.description = b.description();
        s.icon = b.icon() == null || b.icon().isBlank() ? "📘" : b.icon();
        s.category = b.category(); s.displayOrder = b.displayOrder() == null ? 99 : b.displayOrder();
    }

    // ---- topics ----
    @GetMapping("/topics")
    public List<Topic> listTopics(@RequestParam(required = false) Long subjectId) {
        List<Topic> all = subjectId == null ? topics.findAll() : topics.findBySubjectOrderBySortOrderAsc(subjects.findById(subjectId).orElseThrow(() -> missing("Subject")));
        all = new ArrayList<>(all);
        all.sort(Comparator.comparing((Topic t) -> t.subject.displayOrder).thenComparingInt(t -> t.sortOrder));
        return all;
    }

    @PostMapping("/topics")
    public Topic createTopic(@Valid @RequestBody TopicBody b) {
        Topic t = new Topic();
        applyTopic(t, b);
        return topics.save(t);
    }

    @PutMapping("/topics/{id}")
    public Topic updateTopic(@PathVariable Long id, @Valid @RequestBody TopicBody b) {
        Topic t = topics.findById(id).orElseThrow(() -> missing("Topic"));
        applyTopic(t, b);
        return topics.save(t);
    }

    @DeleteMapping("/topics/{id}")
    @Transactional
    public Map<String, Object> deleteTopic(@PathVariable Long id) {
        Topic t = topics.findById(id).orElseThrow(() -> missing("Topic"));
        progress.deleteByTopic(t);
        bookmarks.deleteByTopic(t);
        notes.deleteByTopic(t);
        topics.delete(t);
        return Util.map("deleted", true);
    }

    private void applyTopic(Topic t, TopicBody b) {
        if (!LEVELS.contains(b.level())) throw bad("Level must be Beginner, Intermediate or Advanced.");
        t.subject = subjects.findById(b.subjectId()).orElseThrow(() -> bad("Subject does not exist."));
        t.title = b.title().trim(); t.level = b.level(); t.content = b.content();
        t.codeExample = b.codeExample(); t.practiceQuestions = b.practiceQuestions();
        t.sortOrder = b.sortOrder() == null ? 99 : b.sortOrder();
    }

    // ---- questions ----
    @GetMapping("/questions")
    public List<Question> listQuestions(@RequestParam(required = false) Long subjectId) {
        List<Question> all = new ArrayList<>(questions.findAll());
        all.removeIf(q -> subjectId != null && !q.subject.id.equals(subjectId));
        all.sort(Comparator.comparing(q -> q.id));
        return all;
    }

    @PostMapping("/questions")
    public Question createQuestion(@Valid @RequestBody QuestionBody b) {
        Question q = new Question();
        applyQuestion(q, b);
        return questions.save(q);
    }

    @PutMapping("/questions/{id}")
    public Question updateQuestion(@PathVariable Long id, @Valid @RequestBody QuestionBody b) {
        Question q = questions.findById(id).orElseThrow(() -> missing("Question"));
        applyQuestion(q, b);
        return questions.save(q);
    }

    @DeleteMapping("/questions/{id}")
    @Transactional
    public Map<String, Object> deleteQuestion(@PathVariable Long id) {
        Question q = questions.findById(id).orElseThrow(() -> missing("Question"));
        answers.deleteByQuestion(q);
        questions.delete(q);
        return Util.map("deleted", true);
    }

    private void applyQuestion(Question q, QuestionBody b) {
        if (!DIFFS.contains(b.difficulty())) throw bad("Difficulty must be Easy, Medium or Hard.");
        q.subject = subjects.findById(b.subjectId()).orElseThrow(() -> bad("Subject does not exist."));
        q.topicTag = b.topicTag(); q.difficulty = b.difficulty(); q.questionText = b.questionText().trim();
        q.optionA = b.optionA(); q.optionB = b.optionB(); q.optionC = b.optionC(); q.optionD = b.optionD();
        q.correctOption = b.correctOption(); q.explanation = b.explanation();
    }

    // ---- attempts ----
    @GetMapping("/attempts")
    public List<Map<String, Object>> allAttempts() {
        return attempts.findTop100ByOrderByCreatedAtDesc().stream().map(a -> Util.map("id", a.id, "student", a.user.name, "email", a.user.email,
                "title", a.title, "difficulty", a.difficulty, "total", a.totalQuestions, "correct", a.correctCount,
                "percentage", a.percentage, "timeTaken", a.timeTakenSeconds, "createdAt", a.createdAt)).toList();
    }
}
