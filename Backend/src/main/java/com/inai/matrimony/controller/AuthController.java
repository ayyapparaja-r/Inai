package com.inai.matrimony.controller;

import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.AuthDtos.AuthResponse;
import com.inai.matrimony.dto.AuthDtos.LoginRequest;
import com.inai.matrimony.dto.AuthDtos.RefreshRequest;
import com.inai.matrimony.dto.AuthDtos.RegisterRequest;
import com.inai.matrimony.service.AuthService;
import com.inai.matrimony.service.MessageHelper;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {
    private final AuthService authService;
    private final MessageHelper messages;

    public AuthController(AuthService authService, MessageHelper messages) {
        this.authService = authService;
        this.messages = messages;
    }

    @PostMapping("/register")
    public ApiResponse<AuthResponse> register(@Valid @RequestBody RegisterRequest req) {
        return ApiResponse.ok(messages.get("auth.register.success"), authService.register(req));
    }

    @PostMapping("/login")
    public ApiResponse<AuthResponse> login(@Valid @RequestBody LoginRequest req) {
        return ApiResponse.ok(messages.get("auth.login.success"), authService.login(req));
    }

    @PostMapping("/refresh")
    public ApiResponse<AuthResponse> refresh(@Valid @RequestBody RefreshRequest req) {
        return ApiResponse.ok(messages.get("auth.refresh.success"), authService.refresh(req));
    }
}
