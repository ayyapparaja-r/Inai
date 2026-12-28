package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.DomainEnums.ReportTargetType;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "abuse_reports")
public class AbuseReport {
    @Id
    private String id;

    @Indexed
    private String reporterUserId;
    private String reporterProfileCode;
    private ReportTargetType targetType = ReportTargetType.PROFILE;
    private String targetId;
    private String targetProfileCode;
    private String reason;
    private String description;

    @Indexed
    private ReportStatus status = ReportStatus.OPEN;
    private String resolutionNote;
    private String handledByAdminId;
    private Instant createdAt;
    private Instant updatedAt;

    public AbuseReport() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getReporterUserId() { return reporterUserId; }
    public void setReporterUserId(String reporterUserId) { this.reporterUserId = reporterUserId; }

    public String getReporterProfileCode() { return reporterProfileCode; }
    public void setReporterProfileCode(String reporterProfileCode) { this.reporterProfileCode = reporterProfileCode; }

    public ReportTargetType getTargetType() { return targetType; }
    public void setTargetType(ReportTargetType targetType) { this.targetType = targetType; }

    public String getTargetId() { return targetId; }
    public void setTargetId(String targetId) { this.targetId = targetId; }

    public String getTargetProfileCode() { return targetProfileCode; }
    public void setTargetProfileCode(String targetProfileCode) { this.targetProfileCode = targetProfileCode; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public ReportStatus getStatus() { return status; }
    public void setStatus(ReportStatus status) { this.status = status; }

    public String getResolutionNote() { return resolutionNote; }
    public void setResolutionNote(String resolutionNote) { this.resolutionNote = resolutionNote; }

    public String getHandledByAdminId() { return handledByAdminId; }
    public void setHandledByAdminId(String handledByAdminId) { this.handledByAdminId = handledByAdminId; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
