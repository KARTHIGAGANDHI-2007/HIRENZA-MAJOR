package com.curiousfreaks.config;

import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.InputStream;
import java.util.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

/** Seeds learning content (only when the subjects table is empty), achievements and local demo accounts. */
@Component
public class DataInitializer implements CommandLineRunner {
    private static final Logger log = LoggerFactory.getLogger(DataInitializer.class);

    private final SubjectRepository subjects;
    private final TopicRepository topics;
    private final QuestionRepository questions;
    private final CodingProblemRepository problems;
    private final InterviewQuestionRepository interview;
    private final AchievementRepository achievements;
    private final UserRepository users;
    private final PasswordEncoder encoder;
    private final ObjectMapper mapper;
    @Value("${app.seed.demo-users:true}") private boolean seedUsers;
    @Value("${app.demo.password:}") private String demoPassword;

    public DataInitializer(SubjectRepository subjects, TopicRepository topics, QuestionRepository questions, CodingProblemRepository problems,
                           InterviewQuestionRepository interview, AchievementRepository achievements, UserRepository users,
                           PasswordEncoder encoder, ObjectMapper mapper) {
        this.subjects = subjects; this.topics = topics; this.questions = questions; this.problems = problems;
        this.interview = interview; this.achievements = achievements; this.users = users; this.encoder = encoder; this.mapper = mapper;
    }

    @Override
    public void run(String... args) throws Exception {
        seedAchievements();
        if (subjects.count() == 0) seedContent();
        else log.info("Learning content already present - skipping content seed.");
        if (seedUsers) seedDemoUsers();
    }

    private void seedAchievements() {
        String[][] rows = {
            {"FIRST_QUIZ", "First Quiz", "Complete your first quiz", "🎯"},
            {"QUIZ_10", "Quiz Master", "Complete 10 quizzes", "🏅"},
            {"PERFECT_SCORE", "Perfect Score", "Score 100% in a quiz", "💯"},
            {"TOPICS_10", "Curious Mind", "Complete 10 topics", "📚"},
            {"FIRST_CODE", "First Accepted Code", "Get your first accepted coding submission", "💻"},
            {"CODE_5", "Code Warrior", "Get 5 accepted coding submissions", "⚔️"},
            {"NOTE_TAKER", "Note Taker", "Save your first study note", "📝"},
            {"STREAK_3", "On Fire", "Reach a 3-day learning streak", "🔥"},
            {"STREAK_7", "Unstoppable", "Reach a 7-day learning streak", "🚀"},
            {"XP_500", "Rising Star", "Earn 500 XP", "⭐"}};
        for (String[] r : rows) {
            if (achievements.findByCode(r[0]).isEmpty()) {
                Achievement a = new Achievement();
                a.code = r[0]; a.name = r[1]; a.description = r[2]; a.icon = r[3];
                achievements.save(a);
            }
        }
    }

    private void seedContent() throws Exception {
        JsonNode root;
        try (InputStream in = new ClassPathResource("seed/content.json").getInputStream()) {
            root = mapper.readTree(in);
        }
        Map<String, Subject> bySlug = new HashMap<>();
        int order = 1;
        for (JsonNode s : root.path("subjects")) {
            Subject sub = new Subject();
            sub.slug = s.path("slug").asText(); sub.name = s.path("name").asText(); sub.description = s.path("description").asText();
            sub.icon = s.path("icon").asText(); sub.category = s.path("category").asText(); sub.displayOrder = order++;
            sub = subjects.save(sub);
            bySlug.put(sub.slug, sub);
            List<Topic> list = new ArrayList<>();
            int pos = 1;
            for (JsonNode t : s.path("topics")) {
                Topic topic = new Topic();
                topic.subject = sub; topic.title = t.path("title").asText(); topic.level = t.path("level").asText("Beginner");
                topic.content = t.path("content").asText(); topic.codeExample = t.path("code").asText(null);
                topic.practiceQuestions = t.path("practice").asText(null); topic.sortOrder = pos++;
                list.add(topic);
            }
            topics.saveAll(list);
        }
        List<Question> qs = new ArrayList<>();
        for (JsonNode q : root.path("questions")) {
            Subject sub = bySlug.get(q.path("s").asText());
            if (sub == null) continue;
            Question question = new Question();
            question.subject = sub; question.topicTag = q.path("t").asText(null); question.difficulty = q.path("d").asText("Easy");
            question.questionText = q.path("q").asText();
            question.optionA = q.path("o").path(0).asText(); question.optionB = q.path("o").path(1).asText();
            question.optionC = q.path("o").path(2).asText(); question.optionD = q.path("o").path(3).asText();
            question.correctOption = q.path("a").asInt(); question.explanation = q.path("e").asText(null);
            qs.add(question);
        }
        questions.saveAll(qs);
        List<CodingProblem> ps = new ArrayList<>();
        for (JsonNode p : root.path("problems")) {
            CodingProblem cp = new CodingProblem();
            cp.title = p.path("title").asText(); cp.description = p.path("description").asText(); cp.difficulty = p.path("difficulty").asText("Easy");
            cp.starterCode = p.path("starter").asText(null); cp.sampleInput = p.path("sampleInput").asText(""); cp.sampleOutput = p.path("sampleOutput").asText("");
            cp.testCases = p.path("tests").toString();
            ps.add(cp);
        }
        problems.saveAll(ps);
        List<InterviewQuestion> iq = new ArrayList<>();
        for (JsonNode i : root.path("interview")) {
            InterviewQuestion x = new InterviewQuestion();
            x.category = i.path("c").asText(); x.question = i.path("q").asText(); x.sampleAnswer = i.path("a").asText();
            iq.add(x);
        }
        interview.saveAll(iq);
        log.info("Seeded {} subjects, {} questions, {} coding problems, {} interview questions.", bySlug.size(), qs.size(), ps.size(), iq.size());
    }

    private void seedDemoUsers() {
        if (demoPassword == null || demoPassword.length() < 8) {
            log.warn("DEMO_PASSWORD is missing or shorter than 8 characters - demo accounts were not created.");
            return;
        }
        createUser("Demo Admin", "admin@curiousfreaks.local", "ADMIN", 0);
        createUser("Demo Student", "student@curiousfreaks.local", "STUDENT", 120);
        createUser("Priya S", "priya@curiousfreaks.local", "STUDENT", 640);
        createUser("Arjun K", "arjun@curiousfreaks.local", "STUDENT", 410);
        createUser("Meena R", "meena@curiousfreaks.local", "STUDENT", 280);
        log.warn("Local demo accounts are enabled (*.local emails). Change DEMO_PASSWORD or set SEED_DEMO_USERS=false before deploying.");
    }

    private void createUser(String name, String email, String role, int xp) {
        if (users.existsByEmail(email)) return;
        User u = new User();
        u.name = name; u.email = email; u.role = role; u.xp = xp; u.password = encoder.encode(demoPassword);
        users.save(u);
    }
}
