package com.curiousfreaks.repository;

import com.curiousfreaks.model.CodingProblem;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CodingProblemRepository extends JpaRepository<CodingProblem, Long> {
}
