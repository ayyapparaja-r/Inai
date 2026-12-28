package com.inai.matrimony.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public final class AuthDtos {
    private AuthDtos() {}

    public record RegisterRequest(
            @NotBlank @Email String email,
            @NotBlank @Pattern(regexp = "^[0-9]{7,15}$", message = "Mobile number must contain 7 to 15 digits")
            String mobileNumber,
            String countryCode,
            @NotBlank @Size(min = 8, max = 100) String password,
            String preferredLanguage
    ) {}

    public record LoginRequest(
            @NotBlank String identifier,
            @NotBlank String password
    ) {}

    public record RefreshRequest(
            @NotBlank String refreshToken
    ) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    public record AuthResponse(
            String accessToken,
            String refreshToken,
            String userId,
            String profileCode,
            String role,
            boolean mobileVerified,
            boolean emailVerified,
            String preferredLanguage,
            String devMobileOtp,
            String devEmailOtp
    ) {}

    public record AdminLoginRequest(
            @NotBlank @Email String email,
            @NotBlank String password
    ) {}

    public record AdminAuthResponse(
            String accessToken,
            String refreshToken,
            String userId,
            String email,
            String role
    ) {}
}
