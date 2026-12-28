package com.inai.matrimony.controller;

import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.DiscoveryDtos.CompatibilityResponse;
import com.inai.matrimony.dto.DiscoveryDtos.PoruthamRequest;
import com.inai.matrimony.dto.DiscoveryDtos.SearchRequest;
import com.inai.matrimony.dto.ProfileDtos.ProfileSummaryDto;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.security.UserPrincipal;
import com.inai.matrimony.service.CompatibilityService;
import com.inai.matrimony.service.DiscoveryService;
import com.inai.matrimony.service.ProfileService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
public class DiscoveryController {
    private final DiscoveryService discoveryService;
    private final CompatibilityService compatibilityService;
    private final ProfileService profileService;
    private final ProfileStore profileStore;

    public DiscoveryController(DiscoveryService discoveryService,
                               CompatibilityService compatibilityService,
                               ProfileService profileService,
                               ProfileStore profileStore) {
        this.discoveryService = discoveryService;
        this.compatibilityService = compatibilityService;
        this.profileService = profileService;
        this.profileStore = profileStore;
    }

    @GetMapping("/matches")
    public ApiResponse<List<ProfileSummaryDto>> getMatches(@RequestParam(defaultValue = "all") String tab) {
        return ApiResponse.ok("OK", discoveryService.getMatches(SecurityUtils.currentPrincipal(), tab));
    }

    @PostMapping("/search")
    public ApiResponse<List<ProfileSummaryDto>> search(@RequestBody(required = false) SearchRequest req) {
        return ApiResponse.ok("OK", discoveryService.search(SecurityUtils.currentPrincipal(), req));
    }

    @PostMapping("/compatibility/porutham")
    public ApiResponse<CompatibilityResponse> evaluateCompatibility(@Valid @RequestBody PoruthamRequest req) {
        UserPrincipal viewer = SecurityUtils.currentPrincipal();
        Profile viewerProfile = profileService.getOrCreateOwnProfile(viewer);
        Profile targetProfile = profileStore.findByProfileCodeIgnoreCase(req.targetProfileCode())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "PROFILE_NOT_FOUND", "profile.not_found"));
        return ApiResponse.ok("OK", compatibilityService.evaluate(viewerProfile, targetProfile));
    }
}
