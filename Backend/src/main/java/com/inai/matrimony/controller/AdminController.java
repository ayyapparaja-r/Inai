package com.inai.matrimony.controller;

import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.dto.AdminDtos.AdminUserDto;
import com.inai.matrimony.dto.AdminDtos.AuditLogDto;
import com.inai.matrimony.dto.AdminDtos.DashboardMetricsDto;
import com.inai.matrimony.dto.AdminDtos.MasterDataDto;
import com.inai.matrimony.dto.AdminDtos.MasterDataRequest;
import com.inai.matrimony.dto.AdminDtos.PhotoModerationItemDto;
import com.inai.matrimony.dto.AdminDtos.PhotoModerationRequest;
import com.inai.matrimony.dto.AdminDtos.ReportActionRequest;
import com.inai.matrimony.dto.AdminDtos.UserStatusUpdateRequest;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.AuthDtos.AdminAuthResponse;
import com.inai.matrimony.dto.AuthDtos.AdminLoginRequest;
import com.inai.matrimony.dto.EngagementDtos.ReportDto;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.service.AdminService;
import com.inai.matrimony.service.AuthService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/admin")
public class AdminController {
    private final AuthService authService;
    private final AdminService adminService;

    public AdminController(AuthService authService, AdminService adminService) {
        this.authService = authService;
        this.adminService = adminService;
    }

    @PostMapping("/auth/login")
    public ApiResponse<AdminAuthResponse> adminLogin(@Valid @RequestBody AdminLoginRequest req, HttpServletRequest httpReq) {
        return ApiResponse.ok("Admin authenticated", authService.adminLogin(req, httpReq.getRemoteAddr()));
    }

    @GetMapping("/dashboard/metrics")
    public ApiResponse<DashboardMetricsDto> getMetrics() {
        return ApiResponse.ok("OK", adminService.getMetrics());
    }

    @GetMapping("/users")
    public ApiResponse<List<AdminUserDto>> listUsers(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) AccountStatus status) {
        return ApiResponse.ok("OK", adminService.listUsers(search, status));
    }

    @PatchMapping("/users/{userId}/status")
    public ApiResponse<AdminUserDto> updateUserStatus(
            @PathVariable String userId,
            @Valid @RequestBody UserStatusUpdateRequest req,
            HttpServletRequest httpReq) {
        return ApiResponse.ok(
                "User status updated",
                adminService.updateUserStatus(SecurityUtils.currentPrincipal(), userId, req, httpReq.getRemoteAddr())
        );
    }

    @GetMapping("/moderation/photos")
    public ApiResponse<List<PhotoModerationItemDto>> listPhotos(@RequestParam(required = false) ModerationStatus status) {
        return ApiResponse.ok("OK", adminService.listPhotosForModeration(status));
    }

    @PatchMapping("/moderation/photos/{photoId}")
    public ApiResponse<PhotoModerationItemDto> moderatePhoto(
            @PathVariable String photoId,
            @Valid @RequestBody PhotoModerationRequest req,
            HttpServletRequest httpReq) {
        return ApiResponse.ok(
                "Photo moderated",
                adminService.moderatePhoto(SecurityUtils.currentPrincipal(), photoId, req, httpReq.getRemoteAddr())
        );
    }

    @GetMapping("/reports")
    public ApiResponse<List<ReportDto>> listReports(@RequestParam(required = false) ReportStatus status) {
        return ApiResponse.ok("OK", adminService.listReports(status));
    }

    @PatchMapping("/reports/{reportId}")
    public ApiResponse<ReportDto> handleReport(
            @PathVariable String reportId,
            @Valid @RequestBody ReportActionRequest req,
            HttpServletRequest httpReq) {
        return ApiResponse.ok(
                "Report updated",
                adminService.handleReport(SecurityUtils.currentPrincipal(), reportId, req, httpReq.getRemoteAddr())
        );
    }

    @GetMapping("/master-data")
    public ApiResponse<List<MasterDataDto>> listMasterData(@RequestParam(required = false) MasterDataCategory category) {
        return ApiResponse.ok("OK", adminService.listMasterData(category, LocaleContextHolder.getLocale()));
    }

    @PostMapping("/master-data")
    public ApiResponse<MasterDataDto> createMasterData(@Valid @RequestBody MasterDataRequest req, HttpServletRequest httpReq) {
        return ApiResponse.ok(
                "Master data created",
                adminService.createMasterData(SecurityUtils.currentPrincipal(), req, LocaleContextHolder.getLocale(), httpReq.getRemoteAddr())
        );
    }

    @PutMapping("/master-data/{id}")
    public ApiResponse<MasterDataDto> updateMasterData(
            @PathVariable String id,
            @Valid @RequestBody MasterDataRequest req,
            HttpServletRequest httpReq) {
        return ApiResponse.ok(
                "Master data updated",
                adminService.updateMasterData(SecurityUtils.currentPrincipal(), id, req, LocaleContextHolder.getLocale(), httpReq.getRemoteAddr())
        );
    }

    @DeleteMapping("/master-data/{id}")
    public ApiResponse<Map<String, Object>> deleteMasterData(@PathVariable String id, HttpServletRequest httpReq) {
        adminService.deleteMasterData(SecurityUtils.currentPrincipal(), id, httpReq.getRemoteAddr());
        return ApiResponse.ok("Master data deleted", Map.of("id", id, "deleted", true));
    }

    @GetMapping("/audit-logs")
    public ApiResponse<List<AuditLogDto>> listAuditLogs() {
        return ApiResponse.ok("OK", adminService.listAuditLogs());
    }
}
