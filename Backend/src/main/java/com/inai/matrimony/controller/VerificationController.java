package com.inai.matrimony.controller;

import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.VerificationDtos.SendOtpRequest;
import com.inai.matrimony.dto.VerificationDtos.SendOtpResponse;
import com.inai.matrimony.dto.VerificationDtos.VerificationStatusResponse;
import com.inai.matrimony.dto.VerificationDtos.VerifyOtpRequest;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.security.UserPrincipal;
import com.inai.matrimony.service.MessageHelper;
import com.inai.matrimony.service.OtpService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/verification")
public class VerificationController {
    private final OtpService otpService;
    private final UserStore userStore;
    private final MessageHelper messages;

    public VerificationController(OtpService otpService, UserStore userStore, MessageHelper messages) {
        this.otpService = otpService;
        this.userStore = userStore;
        this.messages = messages;
    }

    @PostMapping("/send-otp")
    public ApiResponse<SendOtpResponse> sendOtp(@Valid @RequestBody SendOtpRequest req) {
        User user = requireCurrentUser();
        return ApiResponse.ok(messages.get("verification.otp.sent"), otpService.issueOtp(user, req.channel()));
    }

    @PostMapping("/verify-otp")
    public ApiResponse<VerificationStatusResponse> verifyOtp(@Valid @RequestBody VerifyOtpRequest req) {
        User user = requireCurrentUser();
        return ApiResponse.ok(messages.get("verification.otp.verified"), otpService.verifyOtp(user, req.channel(), req.otp()));
    }

    @GetMapping("/status")
    public ApiResponse<VerificationStatusResponse> getStatus() {
        User user = requireCurrentUser();
        return ApiResponse.ok("OK", otpService.buildStatus(user));
    }

    private User requireCurrentUser() {
        UserPrincipal principal = SecurityUtils.currentPrincipal();
        return userStore.findById(principal.getUserId())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "auth.unauthorized"));
    }
}
