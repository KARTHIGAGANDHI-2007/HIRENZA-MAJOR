package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.*;
import com.curiousfreaks.repository.*;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.service.GamificationService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api")
public class ContentController {
    public record NoteBody(Long topicId, @NotBlank(message = "Title is required") @Size(max = 200) String title,
                           @Size(max = 10000, message = "Note is too long") String content) {}

    private final SubjectRepository subjects;
    private final TopicRepository topics;
    private final UserProgressRepository progress;
    private final BookmarkRepository bookmarks;
    private final NoteRepository notes;
    private final CurrentUser current;
    private final GamificationService game;

    public ContentController(SubjectRepository subjects, TopicRepository topics, UserProgressRepository progress,
                             BookmarkRepository bookmarks, NoteRepository notes, CurrentUser current, GamificationService game) {
        this.subjects = subjects; this.topics = topics; this.progress = progress;
        this.bookmarks = bookmarks; this.notes = notes; this.current = current; this.game = game;
    }

    private static ResponseStatusException notFound(String what) { return new ResponseStatusException(HttpStatus.NOT_FOUND, what + " not found"); }

    private Subject findSubject(String key) {
        Optional<Subject> s = subjects.findBySlug(key);
        if (s.isEmpty() && key.matches("\\d+")) s = subjects.findById(Long.parseLong(key));
        return s.orElseThrow(() -> notFound("Subject"));
    }

    @GetMapping("/subjects")
    public List<Map<String, Object>> subjectList() {
        return subjects.findAllByOrderByDisplayOrderAsc().stream().map(s -> Util.map("id", s.id, "slug", s.slug, "name", s.name,
                "description", s.description, "icon", s.icon, "category", s.category, "topicCount", topics.countBySubject(s))).toList();
    }

    @GetMapping("/subjects/{key}/topics")
    public Map<String, Object> topicList(@PathVariable String key) {
        Subject s = findSubject(key);
        Set<Long> doneIds = new HashSet<>();
        current.optional().ifPresent(u -> progress.findByUserOrderByCompletedAtDesc(u).forEach(p -> doneIds.add(p.topic.id)));
        List<Map<String, Object>> list = topics.findBySubjectOrderBySortOrderAsc(s).stream().map(t -> Util.map("id", t.id, "title", t.title,
                "level", t.level, "sortOrder", t.sortOrder, "completed", doneIds.contains(t.id), "subjectName", s.name,
                "subjectSlug", s.slug, "icon", s.icon)).toList();
        return Util.map("subject", s, "topics", list);
    }

    @GetMapping("/topics/{id}")
    public Map<String, Object> topic(@PathVariable Long id) {
        Topic t = topics.findById(id).orElseThrow(() -> notFound("Topic"));
        List<Topic> siblings = topics.findBySubjectOrderBySortOrderAsc(t.subject);
        int idx = -1;
        for (int i = 0; i < siblings.size(); i++) if (siblings.get(i).id.equals(t.id)) idx = i;
        Long prev = idx > 0 ? siblings.get(idx - 1).id : null;
        Long next = idx >= 0 && idx < siblings.size() - 1 ? siblings.get(idx + 1).id : null;
        boolean completed = false, bookmarked = false;
        Optional<User> u = current.optional();
        if (u.isPresent()) {
            completed = progress.findByUserAndTopic(u.get(), t).isPresent();
            bookmarked = bookmarks.findByUserAndTopic(u.get(), t).isPresent();
        }
        return Util.map("topic", t, "prevId", prev, "nextId", next, "completed", completed, "bookmarked", bookmarked,
                "position", idx + 1, "total", siblings.size());
    }

    @PostMapping("/topics/{id}/complete")
    public Map<String, Object> complete(@PathVariable Long id) {
        User u = current.get();
        Topic t = topics.findById(id).orElseThrow(() -> notFound("Topic"));
        boolean isNew = progress.findByUserAndTopic(u, t).isEmpty();
        List<String> badges = List.of();
        int xp = 0;
        if (isNew) {
            UserProgress p = new UserProgress();
            p.user = u; p.topic = t;
            progress.save(p);
            xp = 10;
            badges = game.award(u, xp);
        }
        return Util.map("newlyCompleted", isNew, "xpEarned", xp, "newBadges", badges);
    }

    @DeleteMapping("/topics/{id}/complete")
    public Map<String, Object> uncomplete(@PathVariable Long id) {
        User u = current.get();
        Topic t = topics.findById(id).orElseThrow(() -> notFound("Topic"));
        progress.findByUserAndTopic(u, t).ifPresent(progress::delete);
        return Util.map("completed", false);
    }

    @GetMapping("/progress")
    public Map<String, Object> myProgress() {
        List<Long> ids = progress.findByUserOrderByCompletedAtDesc(current.get()).stream().map(p -> p.topic.id).collect(Collectors.toList());
        return Util.map("completedTopicIds", ids);
    }

    // ---- bookmarks ----
    @GetMapping("/bookmarks")
    public List<Map<String, Object>> myBookmarks() {
        return bookmarks.findByUserOrderByCreatedAtDesc(current.get()).stream().map(b -> Util.map("id", b.id, "topicId", b.topic.id,
                "title", b.topic.title, "subjectName", b.topic.subject.name, "subjectSlug", b.topic.subject.slug, "createdAt", b.createdAt)).toList();
    }

    @PostMapping("/bookmarks/{topicId}")
    public Map<String, Object> toggleBookmark(@PathVariable Long topicId) {
        User u = current.get();
        Topic t = topics.findById(topicId).orElseThrow(() -> notFound("Topic"));
        Optional<Bookmark> existing = bookmarks.findByUserAndTopic(u, t);
        if (existing.isPresent()) {
            bookmarks.delete(existing.get());
            return Util.map("bookmarked", false);
        }
        Bookmark b = new Bookmark();
        b.user = u; b.topic = t;
        bookmarks.save(b);
        return Util.map("bookmarked", true);
    }

    // ---- notes ----
    private Map<String, Object> noteMap(Note n) {
        return Util.map("id", n.id, "title", n.title, "content", n.content, "topicId", n.topic == null ? null : n.topic.id,
                "topicTitle", n.topic == null ? null : n.topic.title, "updatedAt", n.updatedAt);
    }

    @GetMapping("/notes")
    public List<Map<String, Object>> myNotes(@RequestParam(required = false) Long topicId) {
        return notes.findByUserOrderByUpdatedAtDesc(current.get()).stream()
                .filter(n -> topicId == null || (n.topic != null && n.topic.id.equals(topicId))).map(this::noteMap).toList();
    }

    @PostMapping("/notes")
    public Map<String, Object> createNote(@Valid @RequestBody NoteBody body) {
        User u = current.get();
        Note n = new Note();
        n.user = u;
        applyNote(n, body);
        Note saved = notes.save(n);
        List<String> badges = game.award(u, 2);
        Map<String, Object> m = noteMap(saved);
        m.put("newBadges", badges);
        return m;
    }

    @PutMapping("/notes/{id}")
    public Map<String, Object> updateNote(@PathVariable Long id, @Valid @RequestBody NoteBody body) {
        Note n = ownNote(id);
        applyNote(n, body);
        return noteMap(notes.save(n));
    }

    @DeleteMapping("/notes/{id}")
    public Map<String, Object> deleteNote(@PathVariable Long id) {
        notes.delete(ownNote(id));
        return Util.map("deleted", true);
    }

    private Note ownNote(Long id) {
        Note n = notes.findById(id).orElseThrow(() -> notFound("Note"));
        if (!n.user.id.equals(current.get().id)) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "This note belongs to another user.");
        return n;
    }

    private void applyNote(Note n, NoteBody body) {
        n.title = body.title().trim();
        n.content = body.content() == null ? "" : body.content();
        n.topic = body.topicId() == null ? null : topics.findById(body.topicId()).orElseThrow(() -> notFound("Topic"));
        n.updatedAt = LocalDateTime.now();
    }
}
