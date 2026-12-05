package com.curiousfreaks.service;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ChallengeService {
    private final DailyChallengeRepository challenges;
    private final ChallengeCompletionRepository completions;
    private final CodingProblemRepository problems;
    private final QuestionRepository questions;
    private final GamificationService game;

    public ChallengeService(DailyChallengeRepository challenges, ChallengeCompletionRepository completions,
                            CodingProblemRepository problems, QuestionRepository questions, GamificationService game) {
        this.challenges = challenges; this.completions = completions; this.problems = problems;
        this.questions = questions; this.game = game;
    }

    /** Creates today's coding + aptitude challenge and this week's weekly challenge if they do not exist yet. */
    public List<DailyChallenge> ensureCurrent() {
        LocalDate today = LocalDate.now();
        LocalDate monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        List<CodingProblem> ps = new ArrayList<>(problems.findAll());
        ps.sort(Comparator.comparing(p -> p.id));
        List<Question> qs = new ArrayList<>(questions.findAll().stream()
                .filter(q -> q.subject.slug.equals("aptitude") || q.subject.slug.equals("logical-reasoning")).toList());
        qs.sort(Comparator.comparing(q -> q.id));
        List<CodingProblem> hard = ps.stream().filter(p -> "Hard".equals(p.difficulty)).toList();
        List<CodingProblem> weeklyPool = hard.isEmpty() ? ps : hard;

        List<DailyChallenge> result = new ArrayList<>();
        if (!ps.isEmpty()) result.add(ensure(today, "CODING", ps.get(today.getDayOfYear() % ps.size()), null, 30));
        if (!qs.isEmpty()) result.add(ensure(today, "APTITUDE", null, qs.get(today.getDayOfYear() % qs.size()), 20));
        if (!weeklyPool.isEmpty()) result.add(ensure(monday, "WEEKLY", weeklyPool.get((monday.getDayOfYear() / 7) % weeklyPool.size()), null, 100));
        return result;
    }

    private DailyChallenge ensure(LocalDate date, String type, CodingProblem p, Question q, int xp) {
        List<DailyChallenge> existing = challenges.findByChallengeDateAndType(date, type);
        if (!existing.isEmpty()) return existing.get(0);
        DailyChallenge c = new DailyChallenge();
        c.challengeDate = date; c.type = type; c.problem = p; c.question = q; c.xpReward = xp;
        return challenges.save(c);
    }

    public List<Map<String, Object>> list(Optional<User> user) {
        List<Map<String, Object>> out = new ArrayList<>();
        for (DailyChallenge c : ensureCurrent()) {
            boolean done = user.isPresent() && completions.existsByUserAndChallenge(user.get(), c);
            Map<String, Object> m = Util.map("id", c.id, "type", c.type, "date", c.challengeDate, "xpReward", c.xpReward, "completed", done);
            if (c.problem != null) {
                m.put("title", c.problem.title);
                m.put("description", c.problem.description);
                m.put("difficulty", c.problem.difficulty);
                m.put("problemId", c.problem.id);
            }
            if (c.question != null) {
                m.put("title", "Aptitude question of the day");
                m.put("question", c.question.questionText);
                m.put("options", c.question.options());
            }
            out.add(m);
        }
        return out;
    }

    public Map<String, Object> answer(User u, Long challengeId, int selected) {
        DailyChallenge c = challenges.findById(challengeId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Challenge not found"));
        if (c.question == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "This challenge is solved in the Coding Playground.");
        boolean correct = selected == c.question.correctOption;
        List<String> badges = List.of();
        int xp = 0;
        if (correct && !completions.existsByUserAndChallenge(u, c)) {
            badges = complete(u, c);
            xp = c.xpReward;
        }
        return Util.map("correct", correct, "correctOption", c.question.correctOption, "explanation", c.question.explanation,
                "xpEarned", xp, "newBadges", badges);
    }

    /** Called after an accepted coding submission: completes today's / this week's challenge that uses the same problem. */
    public int completeCoding(User u, CodingProblem p) {
        int xp = 0;
        for (DailyChallenge c : ensureCurrent()) {
            if (c.problem != null && c.problem.id.equals(p.id) && !completions.existsByUserAndChallenge(u, c)) {
                complete(u, c);
                xp += c.xpReward;
            }
        }
        return xp;
    }

    private List<String> complete(User u, DailyChallenge c) {
        ChallengeCompletion cc = new ChallengeCompletion();
        cc.user = u; cc.challenge = c;
        completions.save(cc);
        return game.award(u, c.xpReward);
    }
}
