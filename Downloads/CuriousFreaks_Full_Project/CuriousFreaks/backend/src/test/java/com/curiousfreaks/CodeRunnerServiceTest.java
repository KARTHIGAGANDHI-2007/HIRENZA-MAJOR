package com.curiousfreaks;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.curiousfreaks.service.CodeRunnerService;
import com.curiousfreaks.service.ReportService;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

class CodeRunnerServiceTest {

    private CodeRunnerService runner(boolean java) {
        CodeRunnerService r = new CodeRunnerService();
        ReflectionTestUtils.setField(r, "javaOn", java);
        ReflectionTestUtils.setField(r, "timeout", 5);
        return r;
    }

    @Test
    void unconfiguredLanguageIsNeverFaked() {
        CodeRunnerService.Result res = runner(false).run("python", "print(1)", "");
        assertEquals("NOT_CONFIGURED", res.status());
        assertFalse(res.configured());
    }

    @Test
    void dangerousJavaIsBlocked() {
        CodeRunnerService.Result res = runner(true).run("java", "public class Main { public static void main(String[] a){ Runtime.getRuntime(); } }", "");
        assertEquals("BLOCKED", res.status());
    }

    @Test
    void javaHelloWorldRuns() {
        CodeRunnerService.Result res = runner(true).run("java",
                "public class Main { public static void main(String[] a){ System.out.println(\"hi\"); } }", "");
        assertEquals("OK", res.status());
        assertEquals("hi", res.stdout().strip());
    }

    @Test
    void pdfReportHasPdfHeader() {
        byte[] pdf = new ReportService().build(List.of("Hello", "World"));
        assertTrue(new String(pdf, 0, 5, StandardCharsets.ISO_8859_1).startsWith("%PDF-"));
    }
}
