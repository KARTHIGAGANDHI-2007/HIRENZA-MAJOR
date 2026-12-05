package com.curiousfreaks.web;

import com.curiousfreaks.Util;
import com.curiousfreaks.model.User;
import com.curiousfreaks.repository.UserRepository;
import com.curiousfreaks.security.CurrentUser;
import com.curiousfreaks.security.JwtService;
import com.curiousfreaks.service.GamificationService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.Locale;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    public record RegisterRequest(
            @NotBlank(message = "Name is required") @Size(max = 100, message = "Name is too long") String name,
            @NotBlank(message = "Email is required") @Email(message = "Enter a valid email address") @Size(max = 150) String email,
            @NotBlank(message = "Password is required") @Size(min = 8, max = 72, message = "Password must be 8 to 72 characters")
            @Pattern(regexp = "^(?=.*[A-Za-z])(?=.*\\d).+$", message = "Password must contain at least one letter and one number") String password) {}

    public record LoginRequest(@NotBlank(message = "Email is required") String email,
                               @NotBlank(message = "Password is required") String password) {}

    private final UserRepository users;
    private final PasswordEncoder encoder;
    private final JwtService jwt;
    private final CurrentUser current;
    private final GamificationService game;

    public AuthController(UserRepository users, PasswordEncoder encoder, JwtService jwt, CurrentUser current, GamificationService game) {
        this.users = users; this.encoder = encoder; this.jwt = jwt; this.current = current; this.game = game;
    }

    @PostMapping("/register")
    public Map<String, Object> register(@Valid @RequestBody RegisterRequest req) {
        String email = req.email().trim().toLowerCase(Locale.ROOT);
        if (users.existsByEmail(email)) throw new ResponseStatusException(HttpStatus.CONFLICT, "An account with this email already exists.");
        User u = new User();
        u.name = req.name().trim();
        u.email = email;
        u.password = encoder.encode(req.password());
        u.role = "STUDENT";
        users.save(u);
        game.touch(u);
        return authResponse(u);
    }

    @PostMapping("/login")
    public Map<String, Object> login(@Valid @RequestBody LoginRequest req) {
        User u = users.findByEmail(req.email().trim().toLowerCase(Locale.ROOT)).orElse(null);
        if (u == null || !encoder.matches(req.password(), u.password)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password.");
        }
        game.touch(u);
        return authResponse(u);
    }

    @PostMapping("/logout")
    public Map<String, Object> logout() {
        return Util.map("message", "Logged out. Please discard the token on the client.");
    }

    @GetMapping("/me")
    public Map<String, Object> me() { return userMap(current.get()); }

    private Map<String, Object> authResponse(User u) {
        return Util.map("token", jwt.generate(u), "user", userMap(u));
    }

    private Map<String, Object> userMap(User u) {
        return Util.map("id", u.id, "name", u.name, "email", u.email, "role", u.role, "xp", u.xp,
                "level", GamificationService.level(u.xp), "streak", u.streak);
    }
}
