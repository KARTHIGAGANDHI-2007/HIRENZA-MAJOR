package com.curiousfreaks.service;

import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

/** Minimal dependency-free PDF writer (plain text, Helvetica, A4). */
@Service
public class ReportService {

    public byte[] build(List<String> rawLines) {
        List<String> lines = new ArrayList<>();
        for (String l : rawLines) wrap(l, 92, lines);
        int perPage = 46;
        int pages = Math.max(1, (lines.size() + perPage - 1) / perPage);
        List<String> objs = new ArrayList<>();
        objs.add("<< /Type /Catalog /Pages 2 0 R >>");
        StringBuilder kids = new StringBuilder();
        for (int i = 0; i < pages; i++) kids.append(4 + 2 * i).append(" 0 R ");
        objs.add("<< /Type /Pages /Kids [" + kids + "] /Count " + pages + " >>");
        objs.add("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>");
        for (int i = 0; i < pages; i++) {
            StringBuilder c = new StringBuilder("BT /F1 11 Tf 50 790 Td 16 TL\n");
            for (int j = i * perPage; j < Math.min(lines.size(), (i + 1) * perPage); j++) {
                c.append('(').append(escape(lines.get(j))).append(") Tj T*\n");
            }
            c.append("ET");
            objs.add("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents " + (5 + 2 * i)
                    + " 0 R /Resources << /Font << /F1 3 0 R >> >> >>");
            objs.add("<< /Length " + c.length() + " >>\nstream\n" + c + "\nendstream");
        }
        StringBuilder pdf = new StringBuilder("%PDF-1.4\n");
        List<Integer> offsets = new ArrayList<>();
        for (int i = 0; i < objs.size(); i++) {
            offsets.add(pdf.length());
            pdf.append(i + 1).append(" 0 obj\n").append(objs.get(i)).append("\nendobj\n");
        }
        int xref = pdf.length();
        pdf.append("xref\n0 ").append(objs.size() + 1).append("\n0000000000 65535 f \n");
        for (int off : offsets) pdf.append(String.format("%010d 00000 n \n", off));
        pdf.append("trailer\n<< /Size ").append(objs.size() + 1).append(" /Root 1 0 R >>\nstartxref\n").append(xref).append("\n%%EOF\n");
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] bytes = pdf.toString().getBytes(StandardCharsets.ISO_8859_1);
        out.write(bytes, 0, bytes.length);
        return out.toByteArray();
    }

    private static String escape(String s) {
        StringBuilder sb = new StringBuilder();
        for (char ch : s.toCharArray()) {
            if (ch == '(' || ch == ')' || ch == '\\') sb.append('\\').append(ch);
            else if (ch < 32 || ch > 126) sb.append('?');
            else sb.append(ch);
        }
        return sb.toString();
    }

    private static void wrap(String line, int width, List<String> out) {
        if (line == null) line = "";
        while (line.length() > width) {
            int cut = line.lastIndexOf(' ', width);
            if (cut < 20) cut = width;
            out.add(line.substring(0, cut));
            line = line.substring(cut).stripLeading();
        }
        out.add(line);
    }
}
