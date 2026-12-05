package com.curiousfreaks.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.Reader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/**
 * Runs student code in a throw-away temp folder with a time limit, an output limit and a memory limit (Java).
 * It also blocks obviously dangerous APIs. This is a basic local safeguard, NOT a full sandbox:
 * for public hosting run the backend inside a container or use a dedicated judge service.
 */
@Service
public class CodeRunnerService {
    private static final Logger log = LoggerFactory.getLogger(CodeRunnerService.class);
    private static final int MAX_OUT = 20000;

    public record Result(String status, String stdout, String stderr, long timeMs, boolean configured) {}
    private record Raw(int exit, String out, String err, boolean timedOut, boolean startFailed, long ms) {}

    @Value("${app.playground.timeout-seconds:10}") private int timeout;
    @Value("${app.playground.java.enabled:true}") private boolean javaOn;
    @Value("${app.playground.python.enabled:false}") private boolean pyOn;
    @Value("${app.playground.c.enabled:false}") private boolean cOn;
    @Value("${app.playground.cpp.enabled:false}") private boolean cppOn;
    @Value("${app.playground.python.command:python}") private String pyCmd;
    @Value("${app.playground.c.command:gcc}") private String gccCmd;
    @Value("${app.playground.cpp.command:g++}") private String gppCmd;

    private static final List<String> JAVA_BLOCKED = List.of("Runtime.getRuntime", "ProcessBuilder", "java.lang.reflect",
            "java.net", "java.nio.file", "java.io.File", "new File(", "Files.", "Paths.", "FileReader", "FileWriter",
            "FileInputStream", "FileOutputStream", "RandomAccessFile", "System.getenv", "System.getProperty",
            "System.setProperty", "System.load", "ClassLoader", "Class.forName", "forName(", "getMethod", "getDeclared",
            "setAccessible", "javax.script", "sun.misc", "jdk.internal", "MethodHandles", "java.awt");
    private static final List<String> PY_BLOCKED = List.of("import os", "from os", "subprocess", "import socket", "shutil",
            "open(", "__import__", "__builtins__", "__subclasses__", "__globals__", "eval(", "exec(", "ctypes", "pathlib",
            "urllib", "requests", "importlib", "sys.modules", "compile(", "globals(");
    private static final List<String> C_BLOCKED = List.of("system(", "popen", "fork(", "execv", "execl", "execp", "fopen",
            "fstream", "unistd.h", "sys/", "asm", "socket", "dlfcn", "remove(", "rename(", "#include </", "#include \"/", "../");

    public Map<String, Boolean> availability() {
        return Map.of("java", javaOn, "python", pyOn, "c", cOn, "cpp", cppOn);
    }

    public Result run(String language, String code, String input) {
        String lang = language == null ? "" : language.toLowerCase(Locale.ROOT);
        if (!Set.of("java", "python", "c", "cpp").contains(lang)) return new Result("ERROR", "", "Unsupported language.", 0, false);
        if (code == null || code.isBlank()) return new Result("ERROR", "", "Please write some code first.", 0, true);
        if (code.length() > 20000) return new Result("ERROR", "", "Code is too long (maximum 20000 characters).", 0, true);
        if (input == null) input = "";
        if (input.length() > 5000) input = input.substring(0, 5000);

        boolean enabled = switch (lang) {
            case "java" -> javaOn;
            case "python" -> pyOn;
            case "c" -> cOn;
            default -> cppOn;
        };
        if (!enabled) {
            return new Result("NOT_CONFIGURED", "", "Execution for " + lang + " is not configured on this server. "
                    + "Install the compiler and enable it in .env (see README, section Code Playground). Nothing was run.", 0, false);
        }
        String blocked = findBlocked(lang, code);
        if (blocked != null) {
            return new Result("BLOCKED", "", "The playground does not allow '" + blocked + "' (safety restriction).", 0, true);
        }

        Path dir = null;
        try {
            dir = Files.createTempDirectory("cf-run-");
            return switch (lang) {
                case "java" -> runJava(dir, code, input);
                case "python" -> runPython(dir, code, input);
                default -> runNative(dir, code, input, lang.equals("c"));
            };
        } catch (IOException e) {
            log.error("Playground I/O error", e);
            return new Result("ERROR", "", "Could not prepare the execution folder.", 0, true);
        } finally {
            deleteQuietly(dir);
        }
    }

    private String findBlocked(String lang, String code) {
        List<String> list = lang.equals("java") ? JAVA_BLOCKED : lang.equals("python") ? PY_BLOCKED : C_BLOCKED;
        for (String token : list) if (code.contains(token)) return token;
        return null;
    }

    private Result runJava(Path dir, String code, String input) throws IOException {
        Files.writeString(dir.resolve("Main.java"), code, StandardCharsets.UTF_8);
        String javaBin = Path.of(System.getProperty("java.home"), "bin", "java").toString();
        List<String> cmd = List.of(javaBin, "-Xmx256m", "-XX:+UseSerialGC", "-Dfile.encoding=UTF-8", "Main.java");
        return toResult(exec(cmd, dir, input, timeout + 8), true);
    }

    private Result runPython(Path dir, String code, String input) throws IOException {
        Files.writeString(dir.resolve("main.py"), code, StandardCharsets.UTF_8);
        return toResult(exec(List.of(pyCmd, "main.py"), dir, input, timeout), false);
    }

    private Result runNative(Path dir, String code, String input, boolean isC) throws IOException {
        String src = isC ? "main.c" : "main.cpp";
        Files.writeString(dir.resolve(src), code, StandardCharsets.UTF_8);
        String exe = System.getProperty("os.name").toLowerCase(Locale.ROOT).contains("win") ? "prog.exe" : "prog";
        List<String> compile = new ArrayList<>(List.of(isC ? gccCmd : gppCmd, src, "-O2", "-o", exe));
        if (!isC) compile.add("-std=c++17");
        Raw c = exec(compile, dir, "", 30);
        if (c.startFailed()) return new Result("NOT_CONFIGURED", "", c.err(), 0, false);
        if (c.exit() != 0 || c.timedOut()) return new Result("COMPILE_ERROR", c.out(), c.err(), c.ms(), true);
        return toResult(exec(List.of(dir.resolve(exe).toString()), dir, input, timeout), false);
    }

    private Result toResult(Raw r, boolean java) {
        if (r.startFailed()) return new Result("NOT_CONFIGURED", "", r.err(), 0, false);
        if (r.timedOut()) return new Result("TIMEOUT", r.out(), "Time limit exceeded. Check for an infinite loop.", r.ms(), true);
        if (r.exit() != 0) {
            boolean compileFail = java && r.err().contains("error: compilation failed");
            return new Result(compileFail ? "COMPILE_ERROR" : "RUNTIME_ERROR", r.out(), r.err(), r.ms(), true);
        }
        return new Result("OK", r.out(), r.err(), r.ms(), true);
    }

    private Raw exec(List<String> cmd, Path dir, String input, int timeoutSec) {
        long t0 = System.currentTimeMillis();
        ProcessBuilder pb = new ProcessBuilder(cmd).directory(dir.toFile());
        Map<String, String> env = pb.environment();
        Map<String, String> keep = new java.util.HashMap<>();
        for (String k : List.of("PATH", "SystemRoot", "TEMP", "TMP", "HOME")) if (env.get(k) != null) keep.put(k, env.get(k));
        env.clear();
        env.putAll(keep);
        Process started;
        try {
            started = pb.start();
        } catch (IOException e) {
            return new Raw(-1, "", "Could not start '" + cmd.get(0) + "'. Is it installed and on PATH? (" + e.getMessage() + ")", false, true, 0);
        }
        final Process p = started;
        CompletableFuture<String> out = CompletableFuture.supplyAsync(() -> readCapped(p.getInputStream()));
        CompletableFuture<String> err = CompletableFuture.supplyAsync(() -> readCapped(p.getErrorStream()));
        try (OutputStream os = p.getOutputStream()) {
            os.write(input.getBytes(StandardCharsets.UTF_8));
        } catch (IOException ignored) {
            // the program may exit without reading its input
        }
        boolean finished = false;
        try {
            finished = p.waitFor(timeoutSec, TimeUnit.SECONDS);
            if (!finished) {
                p.destroyForcibly();
                p.waitFor(2, TimeUnit.SECONDS);
            }
        } catch (InterruptedException e) {
            p.destroyForcibly();
            Thread.currentThread().interrupt();
        }
        String o = await(out), e = await(err);
        return new Raw(finished ? p.exitValue() : -1, o, e, !finished, false, System.currentTimeMillis() - t0);
    }

    private static String await(CompletableFuture<String> f) {
        try { return f.get(3, TimeUnit.SECONDS); } catch (Exception e) { return ""; }
    }

    private static String readCapped(InputStream in) {
        StringBuilder sb = new StringBuilder();
        try (Reader r = new InputStreamReader(in, StandardCharsets.UTF_8)) {
            char[] buf = new char[2048];
            int n;
            while ((n = r.read(buf)) != -1) {
                if (sb.length() < MAX_OUT) sb.append(buf, 0, Math.min(n, MAX_OUT - sb.length()));
            }
        } catch (IOException ignored) {
            // stream closed after the process ended
        }
        if (sb.length() >= MAX_OUT) sb.append("\n...[output truncated]");
        return sb.toString();
    }

    private static void deleteQuietly(Path dir) {
        if (dir == null) return;
        try (Stream<Path> walk = Files.walk(dir)) {
            walk.sorted(Comparator.reverseOrder()).forEach(p -> p.toFile().delete());
        } catch (IOException ignored) {
            // temp folder cleanup is best effort
        }
    }
}
