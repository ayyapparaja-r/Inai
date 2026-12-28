package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.AuditLog;
import com.inai.matrimony.repository.AuditLogStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockAuditLogStore implements AuditLogStore {
    private final ConcurrentHashMap<String, AuditLog> store = new ConcurrentHashMap<>();

    @Override
    public AuditLog save(AuditLog log) {
        if (log.getId() == null || log.getId().isBlank()) {
            log.setId(UUID.randomUUID().toString());
        }
        store.put(log.getId(), log);
        return log;
    }

    @Override
    public List<AuditLog> findAllOrderByCreatedAtDesc() {
        return store.values().stream()
                .sorted(Comparator.comparing(AuditLog::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }
}
