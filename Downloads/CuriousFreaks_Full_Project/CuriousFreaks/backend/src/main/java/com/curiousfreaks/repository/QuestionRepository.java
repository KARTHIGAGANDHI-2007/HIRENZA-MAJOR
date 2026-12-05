package com.curiousfreaks.repository;

import com.curiousfreaks.model.Question;
import com.curiousfreaks.model.Subject;
import org.springframework.data.jpa.repository.JpaRepository;

public interface QuestionRepository extends JpaRepository<Question, Long> {
    long countBySubject(Subject subject);
}
