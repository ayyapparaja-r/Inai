package com.inai.matrimony.repository;

import com.inai.matrimony.domain.ShortlistView;

import java.util.List;
import java.util.Optional;

public interface ShortlistViewStore {
    ShortlistView save(ShortlistView item);
    Optional<ShortlistView> findByActorAndTarget(String actorUserId, String targetUserId);
    List<ShortlistView> findShortlistedByActor(String actorUserId);
    List<ShortlistView> findVisitorsForTarget(String targetUserId);
}
