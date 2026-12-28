package com.inai.matrimony.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.inai.matrimony.domain.DomainEnums.Gender;
import com.inai.matrimony.domain.DomainEnums.MaritalStatus;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import jakarta.validation.constraints.NotBlank;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public final class ProfileDtos {
    private ProfileDtos() {}

    public record FamilyDetailsDto(
            String familyType,
            String familyValues,
            String familyStatus,
            String fatherOccupation,
            String motherOccupation,
            Integer brothersCount,
            Integer sistersCount,
            Integer marriedBrothers,
            Integer marriedSisters,
            String nativePlace,
            String aboutFamily
    ) {}

    public record PhotoItemDto(
            String id,
            String url,
            String caption,
            boolean primary,
            ModerationStatus moderationStatus,
            String rejectionReason,
            Instant uploadedAt
    ) {}

    public record PartnerPreferencesDto(
            Integer minAge,
            Integer maxAge,
            Integer minHeightCm,
            Integer maxHeightCm,
            List<String> religions,
            List<String> communities,
            List<String> motherTongues,
            List<String> educations,
            List<String> cities,
            List<String> maritalStatuses,
            String dietPreference,
            String notes
    ) {}

    public record ProfileUpdateRequest(
            String fullName,
            String profileCreatedBy,
            Gender gender,
            LocalDate dateOfBirth,
            Integer heightCm,
            MaritalStatus maritalStatus,
            String religion,
            String community,
            String subCommunity,
            String motherTongue,
            Map<String, Object> religionDetails,
            String education,
            String college,
            String occupation,
            String employer,
            Long annualIncomeInr,
            String city,
            String state,
            String country,
            String diet,
            String smoking,
            String drinking,
            String bio,
            FamilyDetailsDto familyDetails,
            PartnerPreferencesDto partnerPreferences,
            Boolean profileHidden
    ) {}

    public record PhotoUploadRequest(
            @NotBlank String url,
            String caption,
            Boolean primary
    ) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record ProfileSummaryDto(
            String profileCode,
            String fullName,
            Gender gender,
            Integer age,
            Integer heightCm,
            MaritalStatus maritalStatus,
            String religion,
            String community,
            String motherTongue,
            String education,
            String occupation,
            Long annualIncomeInr,
            String city,
            String state,
            String primaryPhotoUrl,
            int matchScore,
            int completionPercent,
            boolean verified,
            boolean shortlisted,
            String interestStatus
    ) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record ProfileDetailDto(
            String profileCode,
            String userId,
            String fullName,
            String profileCreatedBy,
            Gender gender,
            LocalDate dateOfBirth,
            Integer age,
            Integer heightCm,
            MaritalStatus maritalStatus,
            String religion,
            String community,
            String subCommunity,
            String motherTongue,
            Map<String, Object> religionDetails,
            String education,
            String college,
            String occupation,
            String employer,
            Long annualIncomeInr,
            String city,
            String state,
            String country,
            String diet,
            String smoking,
            String drinking,
            String bio,
            FamilyDetailsDto familyDetails,
            List<PhotoItemDto> photos,
            PartnerPreferencesDto partnerPreferences,
            int completionPercent,
            ModerationStatus moderationStatus,
            boolean verified,
            boolean shortlisted,
            String interestStatus,
            boolean contactVisible,
            @JsonInclude(JsonInclude.Include.NON_NULL) String phoneNumber,
            @JsonInclude(JsonInclude.Include.NON_NULL) String email,
            String maskedPhone,
            String maskedEmail,
            String contactRequestStatus,
            String contactRequestId,
            Instant updatedAt
    ) {}
}
