package com.inai.matrimony.dto;

import com.inai.matrimony.domain.DomainEnums.ContactRequestStatus;
import com.inai.matrimony.domain.DomainEnums.InterestStatus;
import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.DomainEnums.ReportTargetType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;

public final class EngagementDtos {
    private EngagementDtos() {}

    public record InterestCreateRequest(
            String message
    ) {}

    public record InterestActionRequest(
            @NotNull String action
    ) {}

    public record InterestDto(
            String id,
            String direction,
            String senderProfileCode,
            String receiverProfileCode,
            String counterpartName,
            Integer counterpartAge,
            String counterpartCity,
            String counterpartReligion,
            String counterpartCommunity,
            String counterpartPhotoUrl,
            InterestStatus status,
            String message,
            Instant createdAt,
            Instant updatedAt
    ) {}

    public record ContactRequestCreateRequest(
            String note
    ) {}

    public record ContactRequestActionRequest(
            @NotBlank String action
    ) {}

    public record ContactPermissionDto(
            String id,
            String direction,
            String ownerProfileCode,
            String requesterProfileCode,
            String counterpartName,
            String counterpartCity,
            String counterpartPhotoUrl,
            ContactRequestStatus status,
            String note,
            Instant requestedAt,
            Instant respondedAt,
            Instant revokedAt
    ) {}

    public record VisitorDto(
            String profileCode,
            String fullName,
            Integer age,
            String city,
            String religion,
            String community,
            String primaryPhotoUrl,
            Instant lastViewedAt,
            int viewCount
    ) {}

    public record NotificationDto(
            String id,
            NotificationType type,
            String title,
            String body,
            String referenceId,
            String referenceProfileCode,
            boolean read,
            Instant createdAt
    ) {}

    public record ReportCreateRequest(
            @NotNull ReportTargetType targetType,
            @NotBlank String targetProfileCode,
            String targetId,
            @NotBlank String reason,
            String description
    ) {}

    public record ReportDto(
            String id,
            String reporterProfileCode,
            ReportTargetType targetType,
            String targetId,
            String targetProfileCode,
            String reason,
            String description,
            ReportStatus status,
            String resolutionNote,
            String handledByAdminId,
            Instant createdAt,
            Instant updatedAt
    ) {}
}
