package com.curiousfreaks.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

/** Calls the Gemini REST API from the server. The API key never reaches the browser. */
@Service
public class AiService {
    private static final Logger log = LoggerFactory.getLogger(AiService.class);
    public static final String NOT_CONFIGURED_MESSAGE = "The AI Tutor is not configured yet. Ask the project owner to set GEMINI_API_KEY in the .env file and restart the backend. "
            + "All other features (lessons, quizzes, coding, dashboard) work without it.";

    private final ObjectMapper mapper;
    private final HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
    @Value("${app.gemini.api-key:}") private String apiKey;
    @Value("${app.gemini.model:gemini-2.5-flash}") private String model;

    public AiService(ObjectMapper mapper) { this.mapper = mapper; }

    public boolean configured() { return apiKey != null && !apiKey.isBlank(); }

    public String ask(String systemPrompt, String userPrompt) {
        try {
            Map<String, Object> body = Map.of(
                    "systemInstruction", Map.of("parts", List.of(Map.of("text", systemPrompt))),
                    "contents", List.of(Map.of("role", "user", "parts", List.of(Map.of("text", userPrompt)))),
                    "generationConfig", Map.of("temperature", 0.4, "maxOutputTokens", 2048));
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create("https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent"))
                    .timeout(Duration.ofSeconds(60))
                    .header("Content-Type", "application/json")
                    .header("x-goog-api-key", apiKey)
                    .POST(HttpRequest.BodyPublishers.ofString(mapper.writeValueAsString(body)))
                    .build();
            HttpResponse<String> res = client.send(req, HttpResponse.BodyHandlers.ofString());
            if (res.statusCode() != 200) {
                log.warn("Gemini API returned HTTP {}: {}", res.statusCode(), res.body());
                throw new ResponseStatusException(HttpStatus.BAD_GATEWAY,
                        "The AI service returned an error (HTTP " + res.statusCode() + "). Check GEMINI_API_KEY and GEMINI_MODEL in .env.");
            }
            JsonNode root = mapper.readTree(res.body());
            String text = root.path("candidates").path(0).path("content").path("parts").path(0).path("text").asText("");
            if (text.isBlank()) throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "The AI service returned an empty answer. Please try again.");
            return text;
        } catch (ResponseStatusException e) {
            throw e;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "The AI request was interrupted.");
        } catch (Exception e) {
            log.warn("Gemini call failed: {}", e.toString());
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Could not reach the AI service. Check your internet connection and API key.");
        }
    }
}
