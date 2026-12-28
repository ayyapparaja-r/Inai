package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.DomainEnums.Role;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.AuthDtos.AdminAuthResponse;
import com.inai.matrimony.dto.AuthDtos.AdminLoginRequest;
import com.inai.matrimony.dto.AuthDtos.AuthResponse;
import com.inai.matrimony.dto.AuthDtos.LoginRequest;
import com.inai.matrimony.dto.AuthDtos.RefreshRequest;
import com.inai.matrimony.dto.AuthDtos.RegisterRequest;
import com.inai.matrimony.dto.VerificationDtos.SendOtpResponse;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.security.JwtService;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Optional;
import java.util.Set;

@Service
public class AuthService {
    private static final Set<String> SUPPORTED_LANGS = Set.of("en", "ta", "te", "ml", "kn", "hi");

    private final UserStore userStore;
    private final ProfileStore profileStore;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final OtpService otpService;
    private final AuditService auditService;

    public AuthService(UserStore userStore,
                       ProfileStore profileStore,
                       PasswordEncoder passwordEncoder,
                       JwtService jwtService,
                       OtpService otpService,
                       AuditService auditService) {
        this.userStore = userStore;
        this.profileStore = profileStore;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.otpService = otpService;
        this.auditService = auditService;
    }

    public AuthResponse register(RegisterRequest req) {
        String email = req.email().trim().toLowerCase();
        String mobile = normalizeMobile(req.mobileNumber());
        String countryCode = (req.countryCode() == null || req.countryCode().isBlank()) ? "+91" : req.countryCode().trim();
        String lang = normalizeLang(req.preferredLanguage());

        if (userStore.existsByEmailIgnoreCase(email) || userStore.existsByMobileNumber(mobile)) {
            throw new ApiException(HttpStatus.CONFLICT, "DUPLICATE_ACCOUNT", "auth.duplicate.account");
        }

        Instant now = Instant.now();
        String profileCode = nextProfileCode();

        User user = new User();
        user.setEmail(email);
        user.setMobileNumber(mobile);
        user.setCountryCode(countryCode);
        user.setPasswordHash(passwordEncoder.encode(req.password()));
        user.setRole(Role.USER);
        user.setStatus(AccountStatus.ACTIVE);
        user.setMobileVerified(false);
        user.setEmailVerified(false);
        user.setPreferredLanguage(lang);
        user.setProfileCode(profileCode);
        user.setCreatedAt(now);
        user.setUpdatedAt(now);
        user = userStore.save(user);

        Profile profile = new Profile();
        profile.setUserId(user.getId());
        profile.setProfileCode(profileCode);
        profile.setModerationStatus(ModerationStatus.APPROVED);
        profile.setCompletionPercent(10);
        profile.setCreatedAt(now);
        profile.setUpdatedAt(now);
        profileStore.save(profile);

        SendOtpResponse mobileOtp = otpService.issueOtp(user, OtpChannel.MOBILE);
        SendOtpResponse emailOtp = otpService.issueOtp(user, OtpChannel.EMAIL);

        String accessToken = jwtService.generateAccessToken(user);
        String refreshToken = jwtService.generateRefreshToken(user);

        return new AuthResponse(
                accessToken,
                refreshToken,
                user.getId(),
                user.getProfileCode(),
                user.getRole().name(),
                user.isMobileVerified(),
                user.isEmailVerified(),
                user.getPreferredLanguage(),
                mobileOtp.devOtp(),
                emailOtp.devOtp()
        );
    }

    public AuthResponse login(LoginRequest req) {
        String identifier = req.identifier().trim();
        Optional<User> userOpt = identifier.contains("@")
                ? userStore.findByEmailIgnoreCase(identifier)
                : userStore.findByMobileNumber(normalizeMobile(identifier));

        User user = userOpt.orElseThrow(() ->
                new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "auth.invalid.credentials"));

        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "auth.invalid.credentials");
        }

        if (user.getStatus() != AccountStatus.ACTIVE) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED", "auth.account.suspended");
        }

        user.setLastLoginAt(Instant.now());
        user.setUpdatedAt(Instant.now());
        userStore.save(user);

        return new AuthResponse(
                jwtService.generateAccessToken(user),
                jwtService.generateRefreshToken(user),
                user.getId(),
                user.getProfileCode(),
                user.getRole().name(),
                user.isMobileVerified(),
                user.isEmailVerified(),
                user.getPreferredLanguage(),
                null,
                null
        );
    }

    public AdminAuthResponse adminLogin(AdminLoginRequest req, String ipAddress) {
        User user = userStore.findByEmailIgnoreCase(req.email().trim())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "auth.invalid.credentials"));

        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "auth.invalid.credentials");
        }

        if (!user.isAdminRole()) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ADMIN_ACCESS_DENIED", "admin.access.denied");
        }

        if (user.getStatus() != AccountStatus.ACTIVE) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED", "auth.account.suspended");
        }

        user.setLastLoginAt(Instant.now());
        user.setUpdatedAt(Instant.now());
        userStore.save(user);

        auditService.logAdminLogin(user, ipAddress);

        return new AdminAuthResponse(
                jwtService.generateAccessToken(user),
                jwtService.generateRefreshToken(user),
                user.getId(),
                user.getEmail(),
                user.getRole().name()
        );
    }

    public AuthResponse refresh(RefreshRequest req) {
        Claims claims;
        try {
            claims = jwtService.parseToken(req.refreshToken());
        } catch (JwtException | IllegalArgumentException ex) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", "auth.unauthorized");
        }
        if (!jwtService.isTokenType(claims, "refresh")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", "auth.unauthorized");
        }

        User user = userStore.findById(claims.getSubject())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", "auth.unauthorized"));

        if (user.getStatus() != AccountStatus.ACTIVE) {
            throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED", "auth.account.suspended");
        }

        return new AuthResponse(
                jwtService.generateAccessToken(user),
                jwtService.generateRefreshToken(user),
                user.getId(),
                user.getProfileCode(),
                user.getRole().name(),
                user.isMobileVerified(),
                user.isEmailVerified(),
                user.getPreferredLanguage(),
                null,
                null
        );
    }

    private synchronized String nextProfileCode() {
        int max = 10000;
        for (User u : userStore.findAll()) {
            String code = u.getProfileCode();
            if (code != null && code.startsWith("IM")) {
                try {
                    int num = Integer.parseInt(code.substring(2));
                    if (num > max) max = num;
                } catch (NumberFormatException ignored) {}
            }
        }
        return "IM" + (max + 1);
    }

    private String normalizeMobile(String raw) {
        if (raw == null) return "";
        String digits = raw.replaceAll("[^0-9]", "");
        if (digits.length() > 10 && digits.startsWith("91")) {
            return digits.substring(2);
        }
        return digits;
    }

    private String normalizeLang(String lang) {
        if (lang == null || lang.isBlank()) return "en";
        String l = lang.trim().toLowerCase();
        return SUPPORTED_LANGS.contains(l) ? l : "en";
    }
}
