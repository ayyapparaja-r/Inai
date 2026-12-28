package com.inai.matrimony.repository;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;

import java.util.List;
import java.util.Optional;

public interface ReportStore {
    AbuseReport save(AbuseReport report);
    Optional<AbuseReport> findById(String id);
    List<AbuseReport> findAll();
    List<AbuseReport> findByStatus(ReportStatus status);
}
