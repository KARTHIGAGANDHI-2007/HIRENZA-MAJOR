package com.curiousfreaks.repository;

import com.curiousfreaks.model.User;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
    List<User> findTop20ByRoleOrderByXpDesc(String role);
    List<User> findByRoleOrderByCreatedAtDesc(String role);
}
