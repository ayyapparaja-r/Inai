package com.inai.matrimony.dto;

import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.DomainEnums.Role;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.Map;

public final class AdminDtos {
    private AdminDtos() {}

    public record DashboardMetricsDto(
            long totalUsers,
            long activeUsers,
            long suspendedUsers,
            long dualVerifiedUsers,
            long totalProfiles,
            long pendingPhotos,
            long openReports,
            long totalInterests,
            long acceptedInterests,
            long activeContactShares,
            long totalMessages,
            long auditLogsCount
    ) {}

    public record AdminUserDto(
            String userId,
            String profileCode,
            String fullName,
            String email,
            String mobileNumber,
            Role role,
            AccountStatus status,
            boolean mobileVerified,
            boolean emailVerified,
            String religion,
            String motherTongue,
            String city,
            int completionPercent,
            Instant createdAt,
            Instant lastLoginAt
    ) {}

    public record UserStatusUpdateRequest(
            @NotNull AccountStatus status,
            String reason
    ) {}

    public record PhotoModerationItemDto(
            String photoId,
            String profileCode,
            String ownerName,
            String ownerUserId,
            String url,
            String caption,
            ModerationStatus moderationStatus,
            String rejectionReason,
            Instant uploadedAt
    ) {}

    public record PhotoModerationRequest(
            @NotBlank String action,
            String reason
    ) {}

    public record ReportActionRequest(
            @NotNull ReportStatus status,
            String resolutionNote
    ) {}

    public record MasterDataRequest(
            @NotNull MasterDataCategory category,
            @NotBlank String key,
            String parentKey,
            @NotNull Map<String, String> labels,
            Integer sortOrder,
            Boolean active
    ) {}

    public record MasterDataDto(
            String id,
            MasterDataCategory category,
            String key,
            String parentKey,
            String label,
            Map<String, String> labels,
            int sortOrder,
            boolean active
    ) {}

    public record AuditLogDto(
            String id,
            String actorUserId,
            String actorEmail,
            String actorRole,
            String action,
            String targetType,
            String targetId,
            String summary,
            Map<String, Object> metadata,
            String ipAddress,
            Instant createdAt
    ) {}
}
