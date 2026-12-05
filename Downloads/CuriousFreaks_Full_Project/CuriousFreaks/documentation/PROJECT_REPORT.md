# CuriousFreaks - Project Report

## 1. Introduction
CuriousFreaks is a web platform where college students learn core subjects, practise coding and aptitude, take timed mock tests, rehearse interviews and track progress for placements. It combines structured lessons, automatic evaluation, gamification and an optional AI tutor.

## 2. Objectives
- Provide beginner-to-advanced learning content for 16 placement-related subjects.
- Give instant, evaluated practice (quizzes, mock tests, coding problems with test cases).
- Show personalised progress, weak topics and recommendations.
- Keep learners motivated using XP, levels, streaks, badges and challenges.
- Give administrators tools to manage content and view student performance.

## 3. System architecture
Three tiers: (1) static frontend (HTML, CSS, JavaScript, Chart.js) served by Spring Boot; (2) REST backend (Spring Boot, Spring Security with JWT, Spring Data JPA); (3) MySQL database. The server also calls the Gemini API and runs Java code in a restricted temporary process.

```
Browser  --HTTP/JSON + JWT-->  Spring Boot  --JPA-->  MySQL
                                  |--> Gemini API (server side key)
                                  |--> JDK process (code playground, time/memory limits)
```

## 4. Modules
Authentication, subject learning, quizzes and mock tests, coding playground, AI tutor and quiz generator, interview practice, placement preparation and tracker, dashboard, gamification, notes, study planner, PDF reports, admin dashboard.

## 5. Technologies
Java 21, Spring Boot 3.3, Spring Security, JJWT, Spring Data JPA/Hibernate, MySQL 8, Maven, HTML5, CSS3, JavaScript, Chart.js, Gemini API.

## 6. Key design decisions
- Passwords hashed with BCrypt; stateless JWT; admin endpoints protected by role.
- Quiz answers are evaluated only on the server; correct answers are never sent with the questions.
- Hidden coding test cases never leave the server.
- AI key stays on the server; when missing, the UI gets a clear "not configured" message instead of fake output.
- Unconfigured languages in the playground report NOT_CONFIGURED instead of simulating a result.
- Weak topic detection uses per-topic accuracy from stored quiz answers (below 60% flagged).
- XP rules: topic +10, quiz 5 per correct answer plus 5 (20 if score is 80% or more), accepted code +25 (first time per problem), daily aptitude +20, daily coding +30, weekly +100. Level = XP / 100 + 1.

## 7. Testing approach
Manual test cases for each module are listed in README section 8. A JUnit test class covers the code runner safeguards and the PDF writer. Recommended further tests: API tests with Postman or REST Assured, Selenium UI tests for login and quiz flow, JMeter load test of the login and quiz endpoints.

## 8. Limitations and future work
No email verification or password reset; no rate limiting; the code playground is a basic safeguard and not a full sandbox; content is seeded in English only; the AI tutor depends on an external API. Future work: containerised judge service, more content, mobile app, teacher dashboards.

## 9. Conclusion
The project delivers an end-to-end learning platform that students can run locally and administrators can extend with new subjects, topics and questions.
