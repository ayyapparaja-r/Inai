package com.inai.matrimony.controller;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.dto.AdminDtos.MasterDataDto;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.ProfileDtos.PhotoItemDto;
import com.inai.matrimony.dto.ProfileDtos.PhotoUploadRequest;
import com.inai.matrimony.dto.ProfileDtos.ProfileDetailDto;
import com.inai.matrimony.dto.ProfileDtos.ProfileUpdateRequest;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.service.MasterDataService;
import com.inai.matrimony.service.MessageHelper;
import com.inai.matrimony.service.ProfileService;
import jakarta.validation.Valid;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Locale;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class ProfileController {
    private final ProfileService profileService;
    private final MasterDataService masterDataService;
    private final MessageHelper messages;

    public ProfileController(ProfileService profileService,
                             MasterDataService masterDataService,
                             MessageHelper messages) {
        this.profileService = profileService;
        this.masterDataService = masterDataService;
        this.messages = messages;
    }

    @GetMapping("/master-data")
    public ApiResponse<Object> getMasterData(
            @RequestParam(required = false) MasterDataCategory category,
            @RequestParam(required = false) String parentKey) {
        Locale locale = LocaleContextHolder.getLocale();
        if (category != null) {
            List<MasterDataDto> items = masterDataService.getByCategory(category, parentKey, locale);
            return ApiResponse.ok("OK", Map.of("category", category.name(), "items", items));
        }
        return ApiResponse.ok("OK", masterDataService.getGroupedActive(locale, parentKey));
    }

    @GetMapping("/profiles/me")
    public ApiResponse<ProfileDetailDto> getMyProfile() {
        return ApiResponse.ok("OK", profileService.getMyProfile(SecurityUtils.currentPrincipal()));
    }

    @PutMapping("/profiles/me")
    public ApiResponse<ProfileDetailDto> updateMyProfile(@Valid @RequestBody ProfileUpdateRequest req) {
        return ApiResponse.ok(
                messages.get("profile.updated"),
                profileService.updateMyProfile(SecurityUtils.currentPrincipal(), req)
        );
    }

    @PostMapping("/profiles/me/photos")
    public ApiResponse<PhotoItemDto> uploadPhoto(@Valid @RequestBody PhotoUploadRequest req) {
        return ApiResponse.ok(
                messages.get("profile.photo.uploaded"),
                profileService.uploadPhoto(SecurityUtils.currentPrincipal(), req)
        );
    }

    @GetMapping("/profiles/{profileCode}")
    public ApiResponse<ProfileDetailDto> getProfile(@PathVariable String profileCode) {
        return ApiResponse.ok("OK", profileService.getProfileByCode(SecurityUtils.currentPrincipal(), profileCode));
    }
}
