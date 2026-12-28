package com.inai.matrimony.service;

import com.inai.matrimony.domain.AuditLog;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.repository.AuditLogStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Map;

@Service
public class AuditService {
    private final AuditLogStore auditLogStore;

    public AuditService(AuditLogStore auditLogStore) {
        this.auditLogStore = auditLogStore;
    }

    public void logAdminAction(UserPrincipal actor,
                               String action,
                               String targetType,
                               String targetId,
                               String summary,
                               Map<String, Object> metadata,
                               String ipAddress) {
        AuditLog log = new AuditLog();
        log.setActorUserId(actor.getUserId());
        log.setActorEmail(actor.getEmail());
        log.setActorRole(actor.getRole().name());
        log.setAction(action);
        log.setTargetType(targetType);
        log.setTargetId(targetId);
        log.setSummary(summary);
        if (metadata != null) log.setMetadata(metadata);
        log.setIpAddress(ipAddress);
        log.setCreatedAt(Instant.now());
        auditLogStore.save(log);
    }

    public void logAdminLogin(User admin, String ipAddress) {
        AuditLog log = new AuditLog();
        log.setActorUserId(admin.getId());
        log.setActorEmail(admin.getEmail());
        log.setActorRole(admin.getRole().name());
        log.setAction("ADMIN_LOGIN");
        log.setTargetType("USER");
        log.setTargetId(admin.getId());
        log.setSummary("Admin portal login succeeded");
        log.setIpAddress(ipAddress);
        log.setCreatedAt(Instant.now());
        auditLogStore.save(log);
    }
}
