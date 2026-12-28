package com.inai.matrimony.dto;

import com.inai.matrimony.domain.DomainEnums.Gender;
import com.inai.matrimony.domain.DomainEnums.MaritalStatus;
import jakarta.validation.constraints.NotBlank;

import java.util.List;

public final class DiscoveryDtos {
    private DiscoveryDtos() {}

    public record SearchRequest(
            Gender gender,
            Integer minAge,
            Integer maxAge,
            Integer minHeightCm,
            Integer maxHeightCm,
            List<String> religions,
            List<String> communities,
            List<String> motherTongues,
            List<String> educations,
            List<String> cities,
            List<MaritalStatus> maritalStatuses,
            Long minIncomeInr,
            String diet,
            String query,
            Boolean photoOnly
    ) {}

    public record PoruthamRequest(
            @NotBlank String targetProfileCode
    ) {}

    public record CompatibilityFactorDto(
            String key,
            String name,
            double score,
            double maxScore,
            boolean matched,
            String remark
    ) {}

    public record CompatibilityResponse(
            String viewerProfileCode,
            String targetProfileCode,
            String mode,
            double overallPercent,
            String verdict,
            Double ashtakootaScore,
            Double ashtakootaMax,
            Integer poruthamMatchedCount,
            Integer poruthamTotal,
            boolean manglikOrDoshamNote,
            List<CompatibilityFactorDto> poruthams,
            List<CompatibilityFactorDto> ashtakoota,
            List<CompatibilityFactorDto> lifestyleFactors,
            String summary
    ) {}
}
