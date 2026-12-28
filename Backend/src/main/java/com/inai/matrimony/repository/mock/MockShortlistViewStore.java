package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.ShortlistView;
import com.inai.matrimony.repository.ShortlistViewStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockShortlistViewStore implements ShortlistViewStore {
    private final ConcurrentHashMap<String, ShortlistView> store = new ConcurrentHashMap<>();

    @Override
    public ShortlistView save(ShortlistView item) {
        if (item.getId() == null || item.getId().isBlank()) {
            item.setId(UUID.randomUUID().toString());
        }
        store.put(item.getId(), item);
        return item;
    }

    @Override
    public Optional<ShortlistView> findByActorAndTarget(String actorUserId, String targetUserId) {
        return store.values().stream()
                .filter(s -> actorUserId.equals(s.getActorUserId()) && targetUserId.equals(s.getTargetUserId()))
                .findFirst();
    }

    @Override
    public List<ShortlistView> findShortlistedByActor(String actorUserId) {
        return store.values().stream()
                .filter(s -> actorUserId.equals(s.getActorUserId()) && s.isShortlisted())
                .toList();
    }

    @Override
    public List<ShortlistView> findVisitorsForTarget(String targetUserId) {
        return store.values().stream()
                .filter(s -> targetUserId.equals(s.getTargetUserId()) && s.getLastViewedAt() != null)
                .sorted(Comparator.comparing(ShortlistView::getLastViewedAt).reversed())
                .toList();
    }
}
