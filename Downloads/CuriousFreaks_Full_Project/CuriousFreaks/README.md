# CuriousFreaks

AI-powered learning, coding practice and placement preparation platform with a Netflix-inspired design.
Frontend: HTML, CSS, JavaScript, Chart.js. Backend: Java 21, Spring Boot 3, Spring Security (JWT), Spring Data JPA. Database: MySQL 8. AI: Gemini API (optional).

> Status note: the source code was written and checked in a sandbox without MySQL, Maven downloads or internet access.
> See section 11 for exactly what was and was not verified. Please read it before you present the project.

---

## 1. What is inside

| Folder / file | Purpose |
|---|---|
| `frontend/` | All pages, CSS and JavaScript (served by the backend at http://localhost:8080) |
| `backend/` | Spring Boot project (`pom.xml`, Java sources, `application.properties`, seed data) |
| `database/schema.sql`, `database/sample-data.sql` | Optional manual database scripts |
| `documentation/` | Project report, API documentation, database documentation |
| `.env.example` | Settings template (copy to `.env`) |
| `START_PROJECT.bat` | One-click start for Windows |

Features: 16 subjects with 180 lessons, 170+ quiz questions, timed quizzes and mock tests, Java code playground with test cases, AI tutor and AI quiz generator, interview practice with AI feedback, placement roadmap and tracker, dashboard with Chart.js charts, XP / levels / streaks / badges / leaderboard, daily and weekly challenges, notes library, study planner, bookmarks, PDF performance report, admin dashboard with role-based access.

## 2. Install the required software (Windows)

1. **JDK 21** (full JDK, not only a JRE). Download "Temurin 21 (LTS)" from https://adoptium.net and install it. Tick the options "Set JAVA_HOME" and "Add to PATH" in the installer.
   Check in a new Command Prompt: `java -version` and `javac -version` must both show version 21.
2. **MySQL 8**: download "MySQL Installer" from https://dev.mysql.com/downloads/installer/ and install "MySQL Server 8". Remember the **root password** you set. Keep the default port 3306.
3. **Visual Studio Code**: https://code.visualstudio.com. Install the extension "Extension Pack for Java" (optional but useful).
4. **Maven**: you do not have to install it. `START_PROJECT.bat` downloads Maven automatically if it is missing. If you prefer to install it yourself, get Apache Maven 3.9.x from https://maven.apache.org/download.cgi and add its `bin` folder to PATH.

## 3. Extract and open in VS Code

1. Right-click `CuriousFreaks_Full_Project.zip` and choose **Extract All...** to a short path such as `C:\Projects\CuriousFreaks`.
2. Open VS Code, choose **File > Open Folder...** and select the extracted `CuriousFreaks` folder (the one that contains `backend` and `frontend`).

## 4. Configure

1. Copy `.env.example` to `.env` (the batch file does this automatically on the first run).
2. Open `.env` and set at least `DB_PASSWORD` to your MySQL root password.
3. Optional: put your Gemini key in `GEMINI_API_KEY` (free key from https://aistudio.google.com). Optional: set `JWT_SECRET` to a random text of 32+ characters.

## 5. Create the database

You have two options. **Option A is enough for most people.**

- **Option A (automatic):** do nothing. The backend creates the database `curiousfreaks`, all tables and all sample content on the first start.
- **Option B (manual scripts):** in Command Prompt run
  ```
  mysql -u root -p < database\schema.sql
  mysql -u root -p < database\sample-data.sql
  ```
  Then start the backend normally. (Demo user accounts are always created by the backend, never by the SQL files.)

## 6. Start the backend and open the site

**Easiest:** double-click `START_PROJECT.bat`. It checks Java, prepares Maven, starts the backend in a new window and opens http://localhost:8080 when the server is ready.

**Manual:** open a terminal in VS Code (Terminal > New Terminal) and run
```
cd backend
mvn spring-boot:run
```
When the log shows `Started CuriousFreaksApplication`, open **http://localhost:8080** in your browser.

## 7. Frontend

The backend serves the `frontend` folder, so you do not need a separate frontend server. Just use http://localhost:8080.
If you prefer VS Code's "Live Server" extension (port 5500), it also works: the JavaScript automatically sends API calls to http://localhost:8080 and the backend allows that origin.

## 8. Demo accounts (local demo credentials only)

| Role | Email | Password |
|---|---|---|
| Student | `student@curiousfreaks.local` | `Demo@12345` |
| Admin | `admin@curiousfreaks.local` | `Demo@12345` |
| Sample students (leaderboard) | `priya@curiousfreaks.local`, `arjun@curiousfreaks.local`, `meena@curiousfreaks.local` | `Demo@12345` |

These accounts exist only for local testing. **Change `DEMO_PASSWORD` in `.env` before the first start (or set `SEED_DEMO_USERS=false` and delete these users) before deploying anywhere public.** The password is read from `.env` only when the accounts are first created.

### How to test each module

1. **Register / Login:** open Sign up, create an account (password needs 8+ characters with a letter and a number). Log out and log in again. Try a wrong password to see the error message. Try registering the same email twice to see the duplicate message.
2. **Home:** scroll the horizontal rows; hover over cards; click a card.
3. **Subjects and lessons:** Explore Subjects > Java. Open a topic, click *Mark as completed*, *Bookmark*, write and save a note, use *Next/Previous*.
4. **Quizzes and mock tests:** Mock Tests (top menu) > Start test. Answer, mark for review, use the question navigator, submit, read the result dashboard and explanations.
5. **Coding playground:** open Coding, pick *Sum of Two Numbers*, write `System.out.println(a + b);` after the TODO, click Run, then Submit. Python/C/C++ show "not configured" unless you enable them (section 10).
6. **Dashboard:** after a quiz and a topic, open Dashboard: statistics, charts, weak topics, badges, daily challenge, leaderboard, *Download PDF report*.
7. **My Space:** notes library, study planner (try *Auto-plan 7 days*), bookmarks, reports.
8. **Placement:** open company tabs, add companies to the tracker.
9. **Interview:** pick a category, write an answer, click *Get AI feedback* (needs a Gemini key).
10. **AI Tutor:** needs `GEMINI_API_KEY`. Without it the page shows a clear "not configured" message and everything else keeps working.
11. **Admin:** go to http://localhost:8080/admin.html, sign in with the admin account, add a topic and a question, then look at Students and Quiz attempts. A normal student account is refused by the server (HTTP 403) on every admin endpoint.

## 9. Troubleshooting

| Problem | Fix |
|---|---|
| `java` or `javac` not recognised | Install JDK 21 and tick "Add to PATH"; open a **new** Command Prompt. |
| `Access denied for user 'root'` | `DB_PASSWORD` in `.env` is wrong. Fix it and restart. |
| `Communications link failure` / connection refused | MySQL is not running. Open *Services* (Win+R, `services.msc`), start **MySQL80**. |
| `Port 8080 was already in use` | Close the other program, or set `SERVER_PORT=8081` in `.env` and open http://localhost:8081. |
| Maven download errors | Check your internet connection or proxy and retry; the first run downloads dependencies. |
| Page shows "Cannot reach the server" | The backend window is closed or still starting. Wait for `Started CuriousFreaksApplication`. |
| Logged out after every restart | Set `JWT_SECRET` in `.env` (32+ characters). |
| Charts are empty | Chart.js loads from a CDN; connect to the internet. |
| AI says "not configured" | Add `GEMINI_API_KEY` to `.env` and restart the backend. HTTP 502 errors mean the key or `GEMINI_MODEL` name is wrong. |
| Java code run shows `NOT_CONFIGURED` / cannot start | The backend must run on a **JDK** (not a JRE). Check `javac -version`. |
| Emoji show as `???` | The database must use utf8mb4 (default in MySQL 8). Use `schema.sql` or let the backend create it. |
| Garbled start after changing seed data | The content is seeded only when the `subjects` table is empty. To reseed: `DROP DATABASE curiousfreaks;` and restart. |

## 10. Code playground and safety

- Java runs with the JDK that runs the backend: temp folder per run, 10 s time limit, 256 MB heap limit, output limit, cleared environment variables, and a blocklist that rejects file, network, process and reflection APIs.
- This is a **basic local safeguard, not a full sandbox**. Do not expose the playground to untrusted users on the internet without running the backend in a locked-down container or using a dedicated judge service.
- Python, C and C++ are **off by default** and the UI says "not configured". To enable one, install the interpreter/compiler (Python, or MinGW-w64 `gcc`/`g++`), make sure it is on PATH, then set `PLAYGROUND_PYTHON=true`, `PLAYGROUND_C=true` or `PLAYGROUND_CPP=true` in `.env` and restart. They use the same time limit and blocklist.

## 11. What was verified and what was not

Verified in the build environment:
- All 55 backend Java files parse without syntax errors with the JDK 21 compiler (full compilation was not possible: Maven and the Spring libraries could not be downloaded there).
- The code-execution service and the PDF writer were compiled against small stubs and run: Java run with input, compile error, timeout, blocked API, "not configured" language, and a structurally valid PDF.
- All JavaScript files pass a syntax check (`node --check`); the text formatter was run in Node; every local link and script in the HTML pages points to an existing file.
- Seed data: coding problem expected outputs were computed by reference solutions; generated aptitude answers were computed by code; every question's topic tag matches a lesson title; `sample-data.sql` has balanced quoting.

**Not verified (please test on your machine):**
- `mvn spring-boot:run` end-to-end (compilation against Spring, Hibernate table creation, Spring Security configuration).
- Any MySQL interaction, including `schema.sql` and `sample-data.sql` execution.
- The Gemini API (key, model name `gemini-2.5-flash`, response handling).
- Browser behaviour: pages were not opened in a browser, so layout and animations are untested.
- `START_PROJECT.bat` was not run on Windows. Python/C/C++ execution paths were not run.
- No automated test run: the JUnit test in `backend/src/test` exists but was not executed.

If the backend fails to compile, copy the first error from the terminal and fix or ask for help; the most likely spots are small type or import issues.

## 12. Security notes

Passwords are hashed with BCrypt; JWT (HS256) authentication; role-based access (`/api/admin/**` requires ADMIN); input validation on all request bodies; CORS limited to configured origins; no API keys or passwords in the source (only in `.env`); the Gemini key is used only by the server. There is no rate limiting or email verification; add them before real deployment.
