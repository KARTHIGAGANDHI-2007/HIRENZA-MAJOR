-- CuriousFreaks MySQL 8 schema.
-- Optional: the backend (Hibernate ddl-auto=update) creates/updates these tables automatically on first start.
-- Run this file only if you prefer to create the database manually:  mysql -u root -p < database/schema.sql
CREATE DATABASE IF NOT EXISTS curiousfreaks CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE curiousfreaks;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL,
  password VARCHAR(100) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'STUDENT',
  xp INT NOT NULL DEFAULT 0,
  streak INT NOT NULL DEFAULT 0,
  longest_streak INT NOT NULL DEFAULT 0,
  last_active_date DATE NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT uk_users_email UNIQUE (email),
  INDEX idx_users_role_xp (role, xp)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subjects (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(60) NOT NULL,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(500) NULL,
  icon VARCHAR(20) NULL,
  category VARCHAR(40) NULL,
  display_order INT NOT NULL DEFAULT 0,
  CONSTRAINT uk_subjects_slug UNIQUE (slug)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS topics (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  subject_id BIGINT NOT NULL,
  title VARCHAR(200) NOT NULL,
  topic_level VARCHAR(20) NOT NULL DEFAULT 'Beginner',
  content TEXT NULL,
  code_example TEXT NULL,
  practice_questions TEXT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_topics_subject FOREIGN KEY (subject_id) REFERENCES subjects(id),
  INDEX idx_topics_subject_order (subject_id, sort_order)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS questions (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  subject_id BIGINT NOT NULL,
  topic_tag VARCHAR(100) NULL,
  difficulty VARCHAR(10) NOT NULL DEFAULT 'Easy',
  question_text TEXT NOT NULL,
  option_a VARCHAR(500) NOT NULL,
  option_b VARCHAR(500) NOT NULL,
  option_c VARCHAR(500) NOT NULL,
  option_d VARCHAR(500) NOT NULL,
  correct_option INT NOT NULL DEFAULT 0,
  explanation TEXT NULL,
  CONSTRAINT fk_questions_subject FOREIGN KEY (subject_id) REFERENCES subjects(id),
  INDEX idx_questions_subject_diff (subject_id, difficulty)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS quiz_attempts (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  subject_id BIGINT NULL,
  title VARCHAR(150) NULL,
  difficulty VARCHAR(10) NULL,
  total_questions INT NOT NULL,
  correct_count INT NOT NULL,
  score INT NOT NULL,
  percentage DOUBLE NOT NULL,
  time_taken_seconds BIGINT NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT fk_attempt_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_attempt_subject FOREIGN KEY (subject_id) REFERENCES subjects(id),
  INDEX idx_attempt_user_time (user_id, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS quiz_answers (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  attempt_id BIGINT NOT NULL,
  question_id BIGINT NOT NULL,
  selected_option INT NOT NULL DEFAULT -1,
  correct BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_answer_attempt FOREIGN KEY (attempt_id) REFERENCES quiz_attempts(id),
  CONSTRAINT fk_answer_question FOREIGN KEY (question_id) REFERENCES questions(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bookmarks (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  topic_id BIGINT NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT uk_bookmark UNIQUE (user_id, topic_id),
  CONSTRAINT fk_bookmark_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_bookmark_topic FOREIGN KEY (topic_id) REFERENCES topics(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notes (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  topic_id BIGINT NULL,
  title VARCHAR(200) NOT NULL,
  content TEXT NULL,
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT fk_note_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_note_topic FOREIGN KEY (topic_id) REFERENCES topics(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_progress (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  topic_id BIGINT NOT NULL,
  completed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT uk_progress UNIQUE (user_id, topic_id),
  CONSTRAINT fk_progress_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_progress_topic FOREIGN KEY (topic_id) REFERENCES topics(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS coding_problems (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  description TEXT NOT NULL,
  difficulty VARCHAR(10) NOT NULL DEFAULT 'Easy',
  starter_code TEXT NULL,
  sample_input TEXT NULL,
  sample_output TEXT NULL,
  test_cases TEXT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS coding_submissions (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  problem_id BIGINT NULL,
  language VARCHAR(20) NOT NULL,
  code TEXT NULL,
  status VARCHAR(30) NOT NULL,
  output TEXT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT fk_sub_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_sub_problem FOREIGN KEY (problem_id) REFERENCES coding_problems(id),
  INDEX idx_sub_user_status (user_id, status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS achievements (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(40) NOT NULL,
  name VARCHAR(100) NOT NULL,
  description VARCHAR(300) NULL,
  icon VARCHAR(20) NULL,
  CONSTRAINT uk_achievement_code UNIQUE (code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_achievements (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  achievement_id BIGINT NOT NULL,
  earned_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT uk_user_achievement UNIQUE (user_id, achievement_id),
  CONSTRAINT fk_ua_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_ua_achievement FOREIGN KEY (achievement_id) REFERENCES achievements(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS daily_challenges (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  challenge_date DATE NOT NULL,
  type VARCHAR(20) NOT NULL,
  question_id BIGINT NULL,
  problem_id BIGINT NULL,
  xp_reward INT NOT NULL DEFAULT 30,
  CONSTRAINT fk_dc_question FOREIGN KEY (question_id) REFERENCES questions(id),
  CONSTRAINT fk_dc_problem FOREIGN KEY (problem_id) REFERENCES coding_problems(id),
  INDEX idx_dc_date_type (challenge_date, type)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS challenge_completions (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  challenge_id BIGINT NOT NULL,
  completed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT uk_challenge_completion UNIQUE (user_id, challenge_id),
  CONSTRAINT fk_cc_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_cc_challenge FOREIGN KEY (challenge_id) REFERENCES daily_challenges(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS study_plans (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  plan_date DATE NOT NULL,
  task VARCHAR(300) NOT NULL,
  done BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_plan_user FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX idx_plan_user_date (user_id, plan_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS placement_tracker (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  company VARCHAR(100) NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'Preparing',
  progress INT NOT NULL DEFAULT 0,
  notes TEXT NULL,
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT fk_tracker_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS interview_questions (
  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  category VARCHAR(40) NOT NULL,
  question TEXT NOT NULL,
  sample_answer TEXT NULL,
  INDEX idx_iq_category (category)
) ENGINE=InnoDB;

-- The leaderboard is computed live from users.xp (role = 'STUDENT'), so it needs no separate table.
-- Roles are stored in users.role ('STUDENT' or 'ADMIN') and enforced by Spring Security.
