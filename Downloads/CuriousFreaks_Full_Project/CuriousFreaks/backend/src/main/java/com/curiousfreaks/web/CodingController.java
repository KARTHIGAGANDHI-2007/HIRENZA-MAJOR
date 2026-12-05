package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.service.ChallengeService;
import com.curiousfreaks.service.CodeRunnerService;
import com.curiousfreaks.service.GamificationService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/coding")
public class CodingController {
    public record RunRequest(@NotBlank(message = "Language is required") String language, String code, String input) {}
    public record SubmitRequest(@NotNull(message = "Problem is required") Long problemId,
                                @NotBlank(message = "Language is required") String language, String code) {}

    private final CodingProblemRepository problems;
    private final CodingSubmissionRepository submissions;
    private final CodeRunnerService runner;
    private final CurrentUser current;
    private final GamificationService game;
    private final ChallengeService challenges;
    private final ObjectMapper mapper;

    public CodingController(CodingProblemRepository problems, CodingSubmissionRepository submissions, CodeRunnerService runner,
                            CurrentUser current, GamificationService game, ChallengeService challenges, ObjectMapper mapper) {
        this.problems = problems; this.submissions = submissions; this.runner = runner; this.current = current;
        this.game = game; this.challenges = challenges; this.mapper = mapper;
    }

    @GetMapping("/problems")
    public List<CodingProblem> list() {
        List<CodingProblem> all = new ArrayList<>(problems.findAll());
        all.sort(Comparator.comparing(p -> p.id));
        return all;
    }

    @GetMapping("/languages")
    public Map<String, Boolean> languages() {
        current.get();
        return runner.availability();
    }

    @PostMapping("/run")
    public Map<String, Object> run(@Valid @RequestBody RunRequest req) {
        current.get();
        CodeRunnerService.Result r = runner.run(req.language(), req.code(), req.input());
        return Util.map("status", r.status(), "stdout", r.stdout(), "stderr", r.stderr(), "timeMs", r.timeMs(), "configured", r.configured());
    }

    @PostMapping("/submit")
    public Map<String, Object> submit(@Valid @RequestBody SubmitRequest req) {
        User u = current.get();
        CodingProblem p = problems.findById(req.problemId()).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Problem not found"));
        JsonNode tests;
        try {
            tests = mapper.readTree(p.testCases == null ? "[]" : p.testCases);
        } catch (Exception e) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "This problem has invalid test cases.");
        }
        List<Map<String, Object>> details = new ArrayList<>();
        String status = "ACCEPTED";
        String lastOutput = "";
        int passed = 0, index = 0;
        for (JsonNode t : tests) {
            index++;
            CodeRunnerService.Result r = runner.run(req.language(), req.code(), t.path("input").asText(""));
            String expected = t.path("output").asText("").strip();
            String actual = r.stdout() == null ? "" : r.stdout().strip();
            String caseStatus;
            if (!"OK".equals(r.status())) caseStatus = r.status();
            else caseStatus = normalize(actual).equals(normalize(expected)) ? "PASSED" : "WRONG_ANSWER";
            Map<String, Object> d = Util.map("case", index, "status", caseStatus);
            if (!"PASSED".equals(caseStatus)) {
                if (index == 1) { d.put("expected", expected); d.put("actual", actual); }
                if (r.stderr() != null && !r.stderr().isBlank()) d.put("error", r.stderr());
                if (status.equals("ACCEPTED")) status = caseStatus;
                lastOutput = r.stderr() != null && !r.stderr().isBlank() ? r.stderr() : actual;
            } else passed++;
            details.add(d);
            if (!"PASSED".equals(caseStatus) && ("NOT_CONFIGURED".equals(caseStatus) || "BLOCKED".equals(caseStatus) || "COMPILE_ERROR".equals(caseStatus))) break;
        }
        if (tests.isEmpty()) status = "NO_TEST_CASES";

        boolean firstAccept = "ACCEPTED".equals(status) && !submissions.existsByUserAndProblemAndStatus(u, p, "ACCEPTED");
        if (!"NOT_CONFIGURED".equals(status)) {
            CodingSubmission s = new CodingSubmission();
            s.user = u; s.problem = p; s.language = req.language().toLowerCase(Locale.ROOT);
            s.code = req.code() == null ? "" : req.code();
            s.status = status;
            s.output = lastOutput.length() > 5000 ? lastOutput.substring(0, 5000) : lastOutput;
            submissions.save(s);
        }
        int xp = 0;
        List<String> badges = List.of();
        if (firstAccept) {
            xp = 25 + challenges.completeCoding(u, p);
            badges = game.award(u, 25);
        }
        return Util.map("status", status, "passed", passed, "total", tests.size(), "details", details,
                "xpEarned", xp, "newBadges", badges);
    }

    @GetMapping("/submissions")
    public List<Map<String, Object>> mine() {
        return submissions.findByUserOrderByCreatedAtDesc(current.get()).stream().limit(50).map(s -> Util.map("id", s.id,
                "problem", s.problem == null ? "Playground" : s.problem.title, "language", s.language, "status", s.status,
                "createdAt", s.createdAt)).toList();
    }

    private static String normalize(String s) {
        return s.replace("\r\n", "\n").lines().map(String::stripTrailing).reduce((a, b) -> a + "\n" + b).orElse("").strip();
    }
}
