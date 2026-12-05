package com.curiousfreaks.repository;

import com.curiousfreaks.model.Question;
import com.curiousfreaks.model.QuizAnswer;
import com.curiousfreaks.model.QuizAttempt;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface QuizAnswerRepository extends JpaRepository<QuizAnswer, Long> {
    List<QuizAnswer> findByAttempt(QuizAttempt attempt);
    void deleteByQuestion(Question question);

    /** Rows: subject name, topic tag, answers given, correct answers. */
    @Query("select q.subject.name, q.topicTag, count(a), sum(case when a.correct = true then 1 else 0 end) "
            + "from QuizAnswer a join a.question q where a.attempt.user.id = :uid group by q.subject.name, q.topicTag")
    List<Object[]> topicStats(@Param("uid") Long uid);
}
