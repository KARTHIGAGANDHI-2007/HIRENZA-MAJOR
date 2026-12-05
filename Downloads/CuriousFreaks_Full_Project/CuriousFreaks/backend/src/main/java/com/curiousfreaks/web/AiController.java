package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.User;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.service.AiService;
import com.curiousfreaks.service.DashboardService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api")
public class AiController {
    public record AskRequest(String mode, @NotBlank(message = "Please type a question") @Size(max = 6000, message = "Question is too long") String prompt,
                             @Size(max = 8000) String code) {}
    public record QuizGenRequest(@NotBlank(message = "Topic is required") @Size(max = 200) String topic, String difficulty,
                                 @Min(1) @Max(10) Integer count) {}
    public record FeedbackRequest(@NotBlank @Size(max = 1000) String question, @NotBlank(message = "Please write your answer first") @Size(max = 4000) String answer,
                                  String category) {}

    private static final String BASE = "You are the CuriousFreaks AI Tutor for college students preparing for placements. Use simple English, short paragraphs and small examples. Never invent facts. ";
    private static final Map<String, String> MODES = Map.of(
            "tutor", BASE + "Explain the concept from zero, then give one simple example and a 2-line summary.",
            "explain-code", BASE + "Explain the given code line by line. If it has loops, show a small trace table of variable values for each iteration.",
            "explain-error", BASE + "Explain the error message in plain language, show the likely cause and the corrected code.",
            "hint", BASE + "Give only hints (maximum 3, from gentle to stronger). Do NOT reveal the full solution.",
            "practice", BASE + "Generate 5 practice questions on the topic with increasing difficulty. Do not give answers unless asked.",
            "example", BASE + "Generate 2 simple, runnable examples with short explanations.",
            "explain-quiz", BASE + "Explain why the correct option is right and why the other options are wrong.");

    private final AiService ai;
    private final CurrentUser current;
    private final DashboardService dashboard;
    private final ObjectMapper mapper;

    public AiController(AiService ai, CurrentUser current, DashboardService dashboard, ObjectMapper mapper) {
        this.ai = ai; this.current = current; this.dashboard = dashboard; this.mapper = mapper;
    }

    @GetMapping("/ai/status")
    public Map<String, Object> status() {
        return Util.map("configured", ai.configured());
    }

    @PostMapping("/ai/ask")
    public Map<String, Object> ask(@Valid @RequestBody AskRequest req) {
        current.get();
        if (!ai.configured()) return Util.map("configured", false, "answer", AiService.NOT_CONFIGURED_MESSAGE);
        String system = MODES.getOrDefault(req.mode() == null ? "tutor" : req.mode(), MODES.get("tutor"));
        String user = req.prompt() + (req.code() == null || req.code().isBlank() ? "" : "\n\nCode:\n" + req.code());
        return Util.map("configured", true, "answer", ai.ask(system, user));
    }

    @PostMapping("/ai/generate-quiz")
    public Map<String, Object> generateQuiz(@Valid @RequestBody QuizGenRequest req) {
        current.get();
        if (!ai.configured()) return Util.map("configured", false, "answer", AiService.NOT_CONFIGURED_MESSAGE, "questions", List.of());
        int n = req.count() == null ? 5 : req.count();
        String diff = req.difficulty() == null || req.difficulty().isBlank() ? "Medium" : req.difficulty();
        String system = "You create multiple-choice questions for college students. Respond with ONLY a JSON array, no markdown, no commentary. "
                + "Each element: {\"question\":string,\"options\":[4 strings],\"answer\":0-3 index of the correct option,\"explanation\":string}. Be factually accurate.";
        String text = ai.ask(system, "Create " + n + " " + diff + " difficulty multiple-choice questions on: " + req.topic());
        text = text.strip();
        if (text.startsWith("```")) {
            text = text.replaceFirst("^```[a-zA-Z]*\\s*", "").replaceFirst("\\s*```$", "").strip();
        }
        try {
            JsonNode arr = mapper.readTree(text);
            if (!arr.isArray()) throw new IllegalStateException("not an array");
            List<Object> questions = new ArrayList<>();
            for (JsonNode q : arr) {
                if (q.path("options").isArray() && q.path("options").size() == 4 && q.has("question") && q.path("answer").isInt()) {
                    questions.add(mapper.convertValue(q, Object.class));
                }
            }
            if (questions.isEmpty()) throw new IllegalStateException("no valid questions");
            return Util.map("configured", true, "questions", questions);
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "The AI returned questions in an unreadable format. Please try again.");
        }
    }

    @GetMapping("/ai/recommendations")
    public Map<String, Object> recommendations() {
        User u = current.get();
        Map<String, Object> d = dashboard.build(u);
        List<?> rec = (List<?>) d.get("recommendedTopics");
        if (!ai.configured()) {
            return Util.map("configured", false, "answer", AiService.NOT_CONFIGURED_MESSAGE, "recommendedTopics", rec);
        }
        String summary = "Average quiz score: " + d.get("averageScore") + "%. Weak subjects: " + d.get("weakSubjects")
                + ". Weak topics: " + d.get("weakTopics") + ". Strong subjects: " + d.get("strongSubjects")
                + ". Completed topics: " + d.get("completedTopics") + ". Coding problems solved: " + d.get("codingSolved") + ". Streak: " + d.get("streak") + " days.";
        String answer = ai.ask(BASE + "Write a short personalised study recommendation (max 180 words) with a 5-point action list, using ONLY the statistics given.", summary);
        return Util.map("configured", true, "answer", answer, "recommendedTopics", rec);
    }

    @PostMapping("/interview/feedback")
    public Map<String, Object> interviewFeedback(@Valid @RequestBody FeedbackRequest req) {
        current.get();
        if (!ai.configured()) return Util.map("configured", false, "answer", AiService.NOT_CONFIGURED_MESSAGE);
        String system = BASE + "You are a placement interviewer. Evaluate the candidate's answer: give a score out of 10, what was good, what was missing, and an improved sample answer (max 150 words).";
        String prompt = "Category: " + (req.category() == null ? "General" : req.category()) + "\nQuestion: " + req.question() + "\nCandidate answer: " + req.answer();
        return Util.map("configured", true, "answer", ai.ask(system, prompt));
    }
}
