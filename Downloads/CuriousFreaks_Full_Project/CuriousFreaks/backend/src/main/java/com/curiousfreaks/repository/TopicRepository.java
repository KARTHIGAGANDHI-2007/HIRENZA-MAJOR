package com.curiousfreaks.repository;

import com.curiousfreaks.model.Subject;
import com.curiousfreaks.model.Topic;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TopicRepository extends JpaRepository<Topic, Long> {
    List<Topic> findBySubjectOrderBySortOrderAsc(Subject subject);
    long countBySubject(Subject subject);
}
