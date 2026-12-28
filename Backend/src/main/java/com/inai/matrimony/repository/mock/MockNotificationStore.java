package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.NotificationItem;
import com.inai.matrimony.repository.NotificationStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockNotificationStore implements NotificationStore {
    private final ConcurrentHashMap<String, NotificationItem> store = new ConcurrentHashMap<>();

    @Override
    public NotificationItem save(NotificationItem item) {
        if (item.getId() == null || item.getId().isBlank()) {
            item.setId(UUID.randomUUID().toString());
        }
        store.put(item.getId(), item);
        return item;
    }

    @Override
    public List<NotificationItem> findByUserIdOrderByCreatedAtDesc(String userId) {
        return store.values().stream()
                .filter(n -> userId.equals(n.getUserId()))
                .sorted(Comparator.comparing(NotificationItem::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }
}
