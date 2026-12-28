package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.repository.ReportStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoReportStore implements ReportStore {
    private final ReportMongoRepository repo;
    public MongoReportStore(ReportMongoRepository repo) { this.repo = repo; }

    @Override public AbuseReport save(AbuseReport r) { return repo.save(r); }
    @Override public Optional<AbuseReport> findById(String id) { return repo.findById(id); }
    @Override public List<AbuseReport> findAll() { return repo.findAllByOrderByCreatedAtDesc(); }
    @Override public List<AbuseReport> findByStatus(ReportStatus status) { return repo.findByStatusOrderByCreatedAtDesc(status); }
}
