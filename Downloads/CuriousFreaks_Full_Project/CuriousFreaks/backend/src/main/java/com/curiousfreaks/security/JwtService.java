package com.curiousfreaks.security;

import com.curiousfreaks.model.User;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Date;
import javax.crypto.SecretKey;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class JwtService {
    private static final Logger log = LoggerFactory.getLogger(JwtService.class);
    private final SecretKey key;
    private final long expiryMs;

    public JwtService(@Value("${app.jwt.secret:}") String secret, @Value("${app.jwt.expiration-hours:24}") long hours) {
        if (secret == null || secret.getBytes(StandardCharsets.UTF_8).length < 32) {
            log.warn("JWT_SECRET is missing or shorter than 32 characters. A random secret is used for this run, so logins reset on every restart. Set JWT_SECRET in .env.");
            byte[] random = new byte[48];
            new SecureRandom().nextBytes(random);
            secret = Base64.getEncoder().encodeToString(random);
        }
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.expiryMs = hours * 3600_000L;
    }

    public String generate(User u) {
        return Jwts.builder().subject(u.email).claim("role", u.role)
                .issuedAt(new Date()).expiration(new Date(System.currentTimeMillis() + expiryMs))
                .signWith(key).compact();
    }

    public Claims parse(String token) {
        return Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload();
    }
}
