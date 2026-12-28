package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.AuditLog;
import com.inai.matrimony.repository.AuditLogStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@Profile("mongo")
public class MongoAuditLogStore implements AuditLogStore {
    private final AuditLogMongoRepository repo;
    public MongoAuditLogStore(AuditLogMongoRepository repo) { this.repo = repo; }

    @Override public AuditLog save(AuditLog log) { return repo.save(log); }
    @Override public List<AuditLog> findAllOrderByCreatedAtDesc() { return repo.findAllByOrderByCreatedAtDesc(); }
}
