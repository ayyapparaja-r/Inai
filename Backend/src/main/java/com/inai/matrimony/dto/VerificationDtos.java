package com.inai.matrimony.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public final class VerificationDtos {
    private VerificationDtos() {}

    public record SendOtpRequest(
            @NotNull OtpChannel channel
    ) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record SendOtpResponse(
            OtpChannel channel,
            String maskedDestination,
            int expiresInMinutes,
            int remainingSendsInWindow,
            String devOtp
    ) {}

    public record VerifyOtpRequest(
            @NotNull OtpChannel channel,
            @NotBlank String otp
    ) {}

    public record VerificationStatusResponse(
            boolean mobileVerified,
            boolean emailVerified,
            boolean canAccessProfiles,
            String maskedPhone,
            String maskedEmail
    ) {}
}
