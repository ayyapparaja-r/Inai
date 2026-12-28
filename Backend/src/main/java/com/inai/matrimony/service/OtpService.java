package com.inai.matrimony.service;

import com.inai.matrimony.config.AppProperties;
import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.OtpVerification;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.VerificationDtos.SendOtpResponse;
import com.inai.matrimony.dto.VerificationDtos.VerificationStatusResponse;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.OtpStore;
import com.inai.matrimony.repository.UserStore;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;

@Service
public class OtpService {
    private static final SecureRandom RANDOM = new SecureRandom();

    private final OtpStore otpStore;
    private final UserStore userStore;
    private final VerificationProvider verificationProvider;
    private final PasswordEncoder passwordEncoder;
    private final AppProperties appProperties;
    private final Environment environment;

    public OtpService(OtpStore otpStore,
                      UserStore userStore,
                      VerificationProvider verificationProvider,
                      PasswordEncoder passwordEncoder,
                      AppProperties appProperties,
                      Environment environment) {
        this.otpStore = otpStore;
        this.userStore = userStore;
        this.verificationProvider = verificationProvider;
        this.passwordEncoder = passwordEncoder;
        this.appProperties = appProperties;
        this.environment = environment;
    }

    /**
     * Hard production lock: NEVER expose dev OTP codes when the 'prod' profile is active,
     * even if app.verification.expose-dev-otp is misconfigured to true.
     */
    public boolean shouldExposeDevOtp() {
        if (environment.acceptsProfiles(Profiles.of("prod"))) {
            return false;
        }
        return appProperties.getVerification().isExposeDevOtp();
    }

    public SendOtpResponse issueOtp(User user, OtpChannel channel) {
        if (channel == OtpChannel.MOBILE && user.isMobileVerified()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "ALREADY_VERIFIED", "verification.otp.already_verified");
        }
        if (channel == OtpChannel.EMAIL && user.isEmailVerified()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "ALREADY_VERIFIED", "verification.otp.already_verified");
        }

        AppProperties.Verification cfg = appProperties.getVerification();
        Instant now = Instant.now();
        Instant windowStart = now.minus(Duration.ofMinutes(cfg.getSendWindowMinutes()));
        long sentCount = otpStore.countByUserAndChannelSince(user.getId(), channel, windowStart);
        if (sentCount >= cfg.getMaxSendsPerWindow()) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "OTP_RATE_LIMITED", "verification.otp.rate_limited");
        }

        String rawOtp = String.format("%06d", RANDOM.nextInt(1_000_000));
        String destination = channel == OtpChannel.MOBILE
                ? ((user.getCountryCode() != null ? user.getCountryCode() : "+91") + user.getMobileNumber())
                : user.getEmail();

        OtpVerification record = new OtpVerification();
        record.setUserId(user.getId());
        record.setChannel(channel);
        record.setDestination(destination);
        record.setOtpHash(passwordEncoder.encode(rawOtp));
        record.setAttempts(0);
        record.setVerified(false);
        record.setInvalidated(false);
        record.setCreatedAt(now);
        record.setExpiresAt(now.plus(Duration.ofMinutes(cfg.getOtpExpiryMinutes())));
        otpStore.save(record);

        verificationProvider.sendOtp(channel, destination, rawOtp);

        int remaining = Math.max(0, cfg.getMaxSendsPerWindow() - (int) sentCount - 1);
        String maskedDest = channel == OtpChannel.MOBILE
                ? maskPhone(user.getCountryCode(), user.getMobileNumber())
                : maskEmail(user.getEmail());

        String devOtp = shouldExposeDevOtp() ? rawOtp : null;
        return new SendOtpResponse(channel, maskedDest, cfg.getOtpExpiryMinutes(), remaining, devOtp);
    }

    public VerificationStatusResponse verifyOtp(User user, OtpChannel channel, String submittedOtp) {
        if (channel == OtpChannel.MOBILE && user.isMobileVerified()) {
            return buildStatus(user);
        }
        if (channel == OtpChannel.EMAIL && user.isEmailVerified()) {
            return buildStatus(user);
        }

        OtpVerification record = otpStore.findLatestByUserAndChannel(user.getId(), channel)
                .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "OTP_EXPIRED", "verification.otp.expired"));

        if (record.isInvalidated()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "OTP_INVALIDATED", "verification.otp.invalidated");
        }
        if (record.isVerified()) {
            return buildStatus(user);
        }
        if (Instant.now().isAfter(record.getExpiresAt())) {
            record.setInvalidated(true);
            otpStore.save(record);
            throw new ApiException(HttpStatus.BAD_REQUEST, "OTP_EXPIRED", "verification.otp.expired");
        }

        int maxAttempts = appProperties.getVerification().getMaxAttempts();
        if (record.getAttempts() >= maxAttempts) {
            record.setInvalidated(true);
            otpStore.save(record);
            throw new ApiException(HttpStatus.BAD_REQUEST, "OTP_INVALIDATED", "verification.otp.invalidated");
        }

        String trimmed = submittedOtp == null ? "" : submittedOtp.trim();
        if (!passwordEncoder.matches(trimmed, record.getOtpHash())) {
            int nextAttempts = record.getAttempts() + 1;
            record.setAttempts(nextAttempts);
            if (nextAttempts >= maxAttempts) {
                record.setInvalidated(true);
                otpStore.save(record);
                throw new ApiException(
                        HttpStatus.BAD_REQUEST,
                        "OTP_INVALIDATED",
                        "verification.otp.invalidated",
                        Map.of("attemptsUsed", nextAttempts, "maxAttempts", maxAttempts)
                );
            }
            otpStore.save(record);
            throw new ApiException(
                    HttpStatus.BAD_REQUEST,
                    "OTP_INVALID",
                    "verification.otp.invalid",
                    Map.of("remainingAttempts", maxAttempts - nextAttempts)
            );
        }

        record.setVerified(true);
        record.setVerifiedAt(Instant.now());
        otpStore.save(record);

        if (channel == OtpChannel.MOBILE) {
            user.setMobileVerified(true);
        } else {
            user.setEmailVerified(true);
        }
        user.setUpdatedAt(Instant.now());
        userStore.save(user);

        return buildStatus(user);
    }

    public VerificationStatusResponse buildStatus(User user) {
        return new VerificationStatusResponse(
                user.isMobileVerified(),
                user.isEmailVerified(),
                user.isDualVerified(),
                maskPhone(user.getCountryCode(), user.getMobileNumber()),
                maskEmail(user.getEmail())
        );
    }

    public String maskPhone(String countryCode, String mobileNumber) {
        String cc = (countryCode == null || countryCode.isBlank()) ? "+91" : countryCode;
        return cc + " XXXXX XXXXX";
    }

    public String maskEmail(String email) {
        return "x***@***.com";
    }
}
