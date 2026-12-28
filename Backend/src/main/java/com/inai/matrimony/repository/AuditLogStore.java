package com.inai.matrimony.repository;

import com.inai.matrimony.domain.AuditLog;

import java.util.List;

public interface AuditLogStore {
    AuditLog save(AuditLog log);
    List<AuditLog> findAllOrderByCreatedAtDesc();
}
