package com.inai.matrimony.controller;

import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.EngagementDtos.ContactPermissionDto;
import com.inai.matrimony.dto.EngagementDtos.ContactRequestActionRequest;
import com.inai.matrimony.dto.EngagementDtos.ContactRequestCreateRequest;
import com.inai.matrimony.dto.EngagementDtos.InterestActionRequest;
import com.inai.matrimony.dto.EngagementDtos.InterestCreateRequest;
import com.inai.matrimony.dto.EngagementDtos.InterestDto;
import com.inai.matrimony.dto.EngagementDtos.NotificationDto;
import com.inai.matrimony.dto.EngagementDtos.ReportCreateRequest;
import com.inai.matrimony.dto.EngagementDtos.ReportDto;
import com.inai.matrimony.dto.EngagementDtos.VisitorDto;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.service.EngagementService;
import com.inai.matrimony.service.NotificationService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class EngagementController {
    private final EngagementService engagementService;
    private final NotificationService notificationService;

    public EngagementController(EngagementService engagementService, NotificationService notificationService) {
        this.engagementService = engagementService;
        this.notificationService = notificationService;
    }

    @PostMapping("/interests/{targetProfileCode}")
    public ApiResponse<InterestDto> sendInterest(
            @PathVariable String targetProfileCode,
            @RequestBody(required = false) InterestCreateRequest req) {
        String msg = req != null ? req.message() : null;
        return ApiResponse.ok("Interest sent", engagementService.sendInterest(SecurityUtils.currentPrincipal(), targetProfileCode, msg));
    }

    @PatchMapping("/interests/{interestId}")
    public ApiResponse<InterestDto> actOnInterest(
            @PathVariable String interestId,
            @Valid @RequestBody InterestActionRequest req) {
        return ApiResponse.ok("Interest updated", engagementService.actOnInterest(SecurityUtils.currentPrincipal(), interestId, req.action()));
    }

    @GetMapping("/interests")
    public ApiResponse<List<InterestDto>> listInterests(@RequestParam(defaultValue = "received") String tab) {
        return ApiResponse.ok("OK", engagementService.listInterests(SecurityUtils.currentPrincipal(), tab));
    }

    @PostMapping("/contact-requests/{targetProfileCode}")
    public ApiResponse<ContactPermissionDto> requestContact(
            @PathVariable String targetProfileCode,
            @RequestBody(required = false) ContactRequestCreateRequest req) {
        String note = req != null ? req.note() : null;
        return ApiResponse.ok("Contact request sent", engagementService.requestContact(SecurityUtils.currentPrincipal(), targetProfileCode, note));
    }

    @PatchMapping("/contact-requests/{requestId}")
    public ApiResponse<ContactPermissionDto> actOnContactRequest(
            @PathVariable String requestId,
            @Valid @RequestBody ContactRequestActionRequest req) {
        return ApiResponse.ok("Contact request updated", engagementService.actOnContactRequest(SecurityUtils.currentPrincipal(), requestId, req.action()));
    }

    @GetMapping("/contact-requests")
    public ApiResponse<List<ContactPermissionDto>> listContactRequests(@RequestParam(defaultValue = "incoming") String direction) {
        return ApiResponse.ok("OK", engagementService.listContactRequests(SecurityUtils.currentPrincipal(), direction));
    }

    @PostMapping("/shortlists/{targetProfileCode}")
    public ApiResponse<Map<String, Object>> addShortlist(@PathVariable String targetProfileCode) {
        engagementService.addShortlist(SecurityUtils.currentPrincipal(), targetProfileCode);
        return ApiResponse.ok("Shortlisted", Map.of("profileCode", targetProfileCode, "shortlisted", true));
    }

    @DeleteMapping("/shortlists/{targetProfileCode}")
    public ApiResponse<Map<String, Object>> removeShortlist(@PathVariable String targetProfileCode) {
        engagementService.removeShortlist(SecurityUtils.currentPrincipal(), targetProfileCode);
        return ApiResponse.ok("Removed from shortlist", Map.of("profileCode", targetProfileCode, "shortlisted", false));
    }

    @GetMapping("/profile-visitors")
    public ApiResponse<List<VisitorDto>> getVisitors() {
        return ApiResponse.ok("OK", engagementService.getVisitors(SecurityUtils.currentPrincipal()));
    }

    @GetMapping("/notifications")
    public ApiResponse<List<NotificationDto>> getNotifications() {
        return ApiResponse.ok("OK", notificationService.getForUser(SecurityUtils.currentPrincipal().getUserId()));
    }

    @PostMapping("/reports")
    public ApiResponse<ReportDto> createReport(@Valid @RequestBody ReportCreateRequest req) {
        return ApiResponse.ok("Report submitted", engagementService.createReport(SecurityUtils.currentPrincipal(), req));
    }
}
