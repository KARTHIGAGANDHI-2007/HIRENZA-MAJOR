package com.curiousfreaks.repository;

import com.curiousfreaks.model.CodingProblem;
import com.curiousfreaks.model.CodingSubmission;
import com.curiousfreaks.model.User;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CodingSubmissionRepository extends JpaRepository<CodingSubmission, Long> {
    List<CodingSubmission> findByUserOrderByCreatedAtDesc(User user);
    boolean existsByUserAndProblemAndStatus(User user, CodingProblem problem, String status);
    long countByUserAndStatus(User user, String status);
}
