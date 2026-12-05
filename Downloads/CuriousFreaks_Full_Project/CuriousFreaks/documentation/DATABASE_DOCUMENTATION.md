# Database documentation (MySQL 8, database `curiousfreaks`)

Tables are created by Hibernate (`ddl-auto=update`) or manually with `database/schema.sql`. All tables use InnoDB and utf8mb4.

| Table | Purpose | Key columns / relationships |
|---|---|---|
| users | Students and admins | `email` UNIQUE, BCrypt `password`, `role` (STUDENT/ADMIN, replaces a separate roles table), `xp`, `streak`, `longest_streak`, `last_active_date` |
| subjects | 16 learning subjects | `slug` UNIQUE, `category`, `display_order` |
| topics | Lessons (content, code, practice) | FK `subject_id`; `topic_level`, `sort_order` |
| questions | Quiz questions | FK `subject_id`; `topic_tag`, `difficulty`, four options, `correct_option` (0-3), `explanation` |
| quiz_attempts | One row per submitted test | FK `user_id`, FK `subject_id` (null for mixed mock tests); marks, percentage, time |
| quiz_answers | Answer per question in an attempt | FK `attempt_id`, FK `question_id`, `selected_option`, `correct` |
| bookmarks | Saved topics | UNIQUE (`user_id`,`topic_id`) |
| notes | Personal notes | FK `user_id`, optional FK `topic_id` |
| user_progress | Completed topics | UNIQUE (`user_id`,`topic_id`) |
| coding_problems | Practice problems | `test_cases` JSON text (hidden from the API) |
| coding_submissions | Code submissions | FK `user_id`, FK `problem_id` (null for playground), `status` |
| achievements / user_achievements | Badges and who earned them | UNIQUE (`user_id`,`achievement_id`) |
| daily_challenges / challenge_completions | Daily, aptitude and weekly challenges and who completed them | FK `question_id` or `problem_id` |
| study_plans | Study planner tasks | FK `user_id`, `plan_date`, `done` |
| placement_tracker | Company preparation tracker | FK `user_id`, `status`, `progress` |
| interview_questions | Interview bank with sample answers | `category` |

Leaderboard: computed from `users.xp` for role STUDENT (no separate table needed, so it can never go out of sync).
Lessons: stored in `topics.content` (the suggested `lessons` and `quiz` tables are merged into `topics` and `quiz_attempts`/`questions` to keep the model simple).

Indexes: user/time on attempts, subject/order on topics, subject/difficulty on questions, user/status on submissions, date/type on challenges, category on interview questions, plus the unique keys above.

Sample data: `database/sample-data.sql` or the automatic seed (`backend/src/main/resources/seed/content.json`) loads 16 subjects, 180 topics, 170+ questions, 15 coding problems, 36 interview questions and 10 badges. Demo users are created by the backend.
