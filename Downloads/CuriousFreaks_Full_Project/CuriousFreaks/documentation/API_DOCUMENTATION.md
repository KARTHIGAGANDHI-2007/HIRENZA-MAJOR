# CuriousFreaks REST API

Base URL: `http://localhost:8080`. Requests and responses are JSON. Protected endpoints need the header `Authorization: Bearer <token>` (token returned by login/register). Errors are returned as `{"error": "message"}` (validation errors also contain `"fields"`).

Access: **Public** = no login; **User** = any logged-in user; **Admin** = ADMIN role only.

## Authentication
| Method | Path | Access | Description |
|---|---|---|---|
| POST | /api/auth/register | Public | Body `{name,email,password}`. Returns `{token,user}`. 409 if the email exists. |
| POST | /api/auth/login | Public | Body `{email,password}`. 401 for wrong credentials. |
| POST | /api/auth/logout | Public | Stateless; the client discards the token. |
| GET | /api/auth/me | User | Current user. |

## Learning content
| Method | Path | Access | Description |
|---|---|---|---|
| GET | /api/subjects | Public | All subjects with topic counts. |
| GET | /api/subjects/{slug}/topics | Public | Subject and its topics (with `completed` flag when logged in). |
| GET | /api/topics/{id} | Public | Lesson, previous/next ids, completed and bookmarked flags. |
| POST/DELETE | /api/topics/{id}/complete | User | Mark / unmark a topic completed (+10 XP first time). |
| GET | /api/progress | User | Completed topic ids. |
| GET | /api/bookmarks | User | Bookmarks. |
| POST | /api/bookmarks/{topicId} | User | Toggle bookmark. |
| GET/POST | /api/notes | User | List (optional `?topicId=`) / create `{topicId?,title,content}`. |
| PUT/DELETE | /api/notes/{id} | User | Update / delete own note. |

## Quizzes
| Method | Path | Access | Description |
|---|---|---|---|
| GET | /api/quiz/questions?subjectId=&difficulty=&count= | User | Random questions without answers. `subjectId=0` means all subjects (mock test). |
| POST | /api/quiz/submit | User | Body `{subjectId,difficulty,title,timeTakenSeconds,answers:[{questionId,selected}]}`. Evaluates on the server, saves the attempt and answers, returns marks, percentage, accuracy, review with explanations, XP and new badges. |
| GET | /api/quiz/attempts | User | Own attempts. |
| GET | /api/quiz/attempts/{id} | User | Review of one attempt (owner or admin). |

## Coding
| Method | Path | Access | Description |
|---|---|---|---|
| GET | /api/coding/problems | Public | Problems (hidden test cases are never returned). |
| GET | /api/coding/languages | User | Which languages are configured. |
| POST | /api/coding/run | User | `{language,code,input}` -> `{status,stdout,stderr,timeMs,configured}`. Status: OK, COMPILE_ERROR, RUNTIME_ERROR, TIMEOUT, BLOCKED, NOT_CONFIGURED. |
| POST | /api/coding/submit | User | `{problemId,language,code}`; runs all test cases, saves the submission, returns ACCEPTED / WRONG_ANSWER / etc. |
| GET | /api/coding/submissions | User | Own submissions. |

## AI (Gemini through the server)
| Method | Path | Access | Description |
|---|---|---|---|
| GET | /api/ai/status | User | `{configured}` |
| POST | /api/ai/ask | User | `{mode,prompt,code?}`; modes: tutor, explain-code, explain-error, hint, practice, example, explain-quiz. |
| POST | /api/ai/generate-quiz | User | `{topic,difficulty,count}` -> validated question array. |
| GET | /api/ai/recommendations | User | Personalised study advice from your statistics. |
| POST | /api/interview/feedback | User | `{question,answer,category}` -> feedback. |
If the key is missing these return `{configured:false, answer:"...not configured..."}` with HTTP 200 and no fake AI text.

## Dashboard and gamification
| Method | Path | Access | Description |
|---|---|---|---|
| GET | /api/dashboard | User | Statistics, weak/strong subjects, weak topics, recommendations, recent activity, badges, chart data. |
| GET | /api/leaderboard | Public | Top 20 students by XP. |
| GET | /api/challenges | Public (completion flags when logged in) | Today's coding and aptitude challenge and this week's challenge. |
| POST | /api/challenges/{id}/answer | User | `{selected}` for aptitude challenges. |
| GET | /api/reports/performance | User | PDF report download. |

## Planner, tracker, interview bank
| Method | Path | Access | Description |
|---|---|---|---|
| GET/POST | /api/planner | User | Study plan items `{planDate,task}`. |
| POST | /api/planner/auto | User | Creates up to 7 daily tasks from recommended topics. |
| PUT | /api/planner/{id}/toggle | User | Toggle done. |
| DELETE | /api/planner/{id} | User | Delete. |
| GET/POST | /api/tracker | User | Placement tracker `{company,status,progress,notes}`. |
| PUT/DELETE | /api/tracker/{id} | User | Update / delete. |
| GET | /api/interview?category= | Public | Interview questions with sample answers. |

## Admin (ADMIN only)
| Method | Path | Description |
|---|---|---|
| GET | /api/admin/students | Students with XP, quizzes and average score. |
| GET | /api/admin/students/{id}/performance | Dashboard data of one student. |
| POST/PUT/DELETE | /api/admin/subjects[/{id}] | Manage subjects (delete blocked while topics/questions exist). |
| GET/POST/PUT/DELETE | /api/admin/topics[/{id}] | Manage topics (`?subjectId=` filter). |
| GET/POST/PUT/DELETE | /api/admin/questions[/{id}] | Manage quiz questions. |
| GET | /api/admin/attempts | Latest 100 quiz attempts of all students. |
