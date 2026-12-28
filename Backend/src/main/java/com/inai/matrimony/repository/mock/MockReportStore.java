package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.repository.ReportStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockReportStore implements ReportStore {
    private final ConcurrentHashMap<String, AbuseReport> store = new ConcurrentHashMap<>();

    @Override
    public AbuseReport save(AbuseReport report) {
        if (report.getId() == null || report.getId().isBlank()) {
            report.setId(UUID.randomUUID().toString());
        }
        store.put(report.getId(), report);
        return report;
    }

    @Override
    public Optional<AbuseReport> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public List<AbuseReport> findAll() {
        return store.values().stream()
                .sorted(Comparator.comparing(AbuseReport::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }

    @Override
    public List<AbuseReport> findByStatus(ReportStatus status) {
        return store.values().stream()
                .filter(r -> r.getStatus() == status)
                .sorted(Comparator.comparing(AbuseReport::getCreatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }
}
