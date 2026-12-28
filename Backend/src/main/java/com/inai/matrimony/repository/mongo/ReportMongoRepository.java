package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;

public interface ReportMongoRepository extends MongoRepository<AbuseReport, String> {
    List<AbuseReport> findAllByOrderByCreatedAtDesc();
    List<AbuseReport> findByStatusOrderByCreatedAtDesc(ReportStatus status);
}
