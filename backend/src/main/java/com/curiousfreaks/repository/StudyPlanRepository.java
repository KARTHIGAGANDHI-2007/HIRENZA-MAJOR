package com.curiousfreaks.repository;

import com.curiousfreaks.model.StudyPlan;
import com.curiousfreaks.model.User;
import java.time.LocalDate;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface StudyPlanRepository extends JpaRepository<StudyPlan, Long> {
    List<StudyPlan> findByUserAndPlanDateGreaterThanEqualOrderByPlanDateAsc(User user, LocalDate from);
}
