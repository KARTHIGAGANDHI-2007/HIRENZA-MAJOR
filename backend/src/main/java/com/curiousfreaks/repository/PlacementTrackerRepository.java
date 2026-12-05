package com.curiousfreaks.repository;

import com.curiousfreaks.model.PlacementTracker;
import com.curiousfreaks.model.User;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PlacementTrackerRepository extends JpaRepository<PlacementTracker, Long> {
    List<PlacementTracker> findByUserOrderByUpdatedAtDesc(User user);
}
