package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.PhotoItem;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.ShortlistView;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.DiscoveryDtos.SearchRequest;
import com.inai.matrimony.dto.ProfileDtos.ProfileSummaryDto;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.ShortlistViewStore;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.stereotype.Service;

import java.util.Comparator;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class DiscoveryService {
    private final ProfileStore profileStore;
    private final UserStore userStore;
    private final ShortlistViewStore shortlistViewStore;
    private final ProfileService profileService;
    private final CompatibilityService compatibilityService;

    public DiscoveryService(ProfileStore profileStore,
                            UserStore userStore,
                            ShortlistViewStore shortlistViewStore,
                            ProfileService profileService,
                            CompatibilityService compatibilityService) {
        this.profileStore = profileStore;
        this.userStore = userStore;
        this.shortlistViewStore = shortlistViewStore;
        this.profileService = profileService;
        this.compatibilityService = compatibilityService;
    }

    public List<ProfileSummaryDto> getMatches(UserPrincipal viewer, String tab) {
        Profile viewerProfile = profileService.getOrCreateOwnProfile(viewer);
        Set<String> shortlistedUserIds = shortlistViewStore.findShortlistedByActor(viewer.getUserId()).stream()
                .map(ShortlistView::getTargetUserId)
                .collect(Collectors.toSet());

        String normalizedTab = tab == null ? "all" : tab.trim().toLowerCase();

        List<Profile> candidates = profileStore.findAll().stream()
                .filter(p -> !viewer.getUserId().equals(p.getUserId()))
                .filter(p -> !p.isProfileHidden())
                .filter(p -> p.getModerationStatus() != ModerationStatus.REJECTED)
                .filter(p -> isActiveVerifiedMember(p.getUserId()))
                .filter(p -> {
                    if ("shortlisted".equals(normalizedTab)) {
                        return shortlistedUserIds.contains(p.getUserId());
                    }
                    // If viewer has a gender set, show opposite gender by default on match feed
                    if (viewerProfile.getGender() != null && p.getGender() != null) {
                        return p.getGender() != viewerProfile.getGender();
                    }
                    return true;
                })
                .toList();

        List<ProfileSummaryDto> summaries = candidates.stream()
                .map(p -> toSummary(viewer, viewerProfile, p, shortlistedUserIds.contains(p.getUserId())))
                .toList();

        return switch (normalizedTab) {
            case "daily" -> summaries.stream()
                    .sorted(Comparator.comparingInt(ProfileSummaryDto::matchScore).reversed())
                    .limit(6)
                    .toList();
            case "new" -> summaries.stream()
                    .sorted(Comparator.comparing(ProfileSummaryDto::profileCode).reversed())
                    .toList();
            case "shortlisted" -> summaries;
            default -> summaries.stream()
                    .sorted(Comparator.comparingInt(ProfileSummaryDto::matchScore).reversed())
                    .toList();
        };
    }

    public List<ProfileSummaryDto> search(UserPrincipal viewer, SearchRequest req) {
        Profile viewerProfile = profileService.getOrCreateOwnProfile(viewer);
        Set<String> shortlistedUserIds = shortlistViewStore.findShortlistedByActor(viewer.getUserId()).stream()
                .map(ShortlistView::getTargetUserId)
                .collect(Collectors.toSet());

        return profileStore.findAll().stream()
                .filter(p -> !viewer.getUserId().equals(p.getUserId()))
                .filter(p -> !p.isProfileHidden())
                .filter(p -> p.getModerationStatus() != ModerationStatus.REJECTED)
                .filter(p -> isActiveVerifiedMember(p.getUserId()))
                .filter(p -> matchesFilter(p, req))
                .map(p -> toSummary(viewer, viewerProfile, p, shortlistedUserIds.contains(p.getUserId())))
                .sorted(Comparator.comparingInt(ProfileSummaryDto::matchScore).reversed())
                .toList();
    }

    private boolean matchesFilter(Profile p, SearchRequest req) {
        if (req == null) return true;
        if (req.gender() != null && p.getGender() != req.gender()) return false;
        Integer age = ContactPrivacyMapper.computeAge(p.getDateOfBirth());
        if (req.minAge() != null && (age == null || age < req.minAge())) return false;
        if (req.maxAge() != null && (age == null || age > req.maxAge())) return false;
        if (req.minHeightCm() != null && (p.getHeightCm() == null || p.getHeightCm() < req.minHeightCm())) return false;
        if (req.maxHeightCm() != null && (p.getHeightCm() == null || p.getHeightCm() > req.maxHeightCm())) return false;
        if (nonEmpty(req.religions()) && !containsIgnoreCase(req.religions(), p.getReligion())) return false;
        if (nonEmpty(req.communities()) && !containsIgnoreCase(req.communities(), p.getCommunity())) return false;
        if (nonEmpty(req.motherTongues()) && !containsIgnoreCase(req.motherTongues(), p.getMotherTongue())) return false;
        if (nonEmpty(req.educations()) && !containsIgnoreCase(req.educations(), p.getEducation())) return false;
        if (nonEmpty(req.cities()) && !containsIgnoreCase(req.cities(), p.getCity())) return false;
        if (nonEmpty(req.maritalStatuses()) && (p.getMaritalStatus() == null || !req.maritalStatuses().contains(p.getMaritalStatus()))) return false;
        if (req.minIncomeInr() != null && (p.getAnnualIncomeInr() == null || p.getAnnualIncomeInr() < req.minIncomeInr())) return false;
        if (req.diet() != null && !req.diet().isBlank() && !req.diet().equalsIgnoreCase(p.getDiet())) return false;
        if (Boolean.TRUE.equals(req.photoOnly()) && primaryApprovedPhoto(p) == null) return false;
        if (req.query() != null && !req.query().isBlank()) {
            String q = req.query().trim().toLowerCase();
            String hay = (s(p.getFullName()) + " " + s(p.getProfileCode()) + " " + s(p.getCity()) + " "
                    + s(p.getCommunity()) + " " + s(p.getOccupation()) + " " + s(p.getReligion())).toLowerCase();
            if (!hay.contains(q)) return false;
        }
        return true;
    }

    private ProfileSummaryDto toSummary(UserPrincipal viewer, Profile viewerProfile, Profile p, boolean shortlisted) {
        User owner = userStore.findById(p.getUserId()).orElse(null);
        int matchScore = compatibilityService.quickMatchScore(viewerProfile, p);
        String interestStatus = profileService.resolveInterestStatus(viewer.getUserId(), p.getUserId());
        return new ProfileSummaryDto(
                p.getProfileCode(),
                p.getFullName(),
                p.getGender(),
                ContactPrivacyMapper.computeAge(p.getDateOfBirth()),
                p.getHeightCm(),
                p.getMaritalStatus(),
                p.getReligion(),
                p.getCommunity(),
                p.getMotherTongue(),
                p.getEducation(),
                p.getOccupation(),
                p.getAnnualIncomeInr(),
                p.getCity(),
                p.getState(),
                primaryApprovedPhoto(p),
                matchScore,
                p.getCompletionPercent(),
                owner != null && owner.isDualVerified(),
                shortlisted,
                interestStatus
        );
    }

    private boolean isActiveVerifiedMember(String userId) {
        return userStore.findById(userId)
                .map(u -> u.getStatus() == AccountStatus.ACTIVE && u.isDualVerified())
                .orElse(false);
    }

    public static String primaryApprovedPhoto(Profile p) {
        if (p == null || p.getPhotos() == null) return null;
        return p.getPhotos().stream()
                .filter(ph -> ph.getModerationStatus() == ModerationStatus.APPROVED)
                .sorted(Comparator.comparing(PhotoItem::isPrimary).reversed())
                .map(PhotoItem::getUrl)
                .findFirst()
                .orElse(null);
    }

    private boolean nonEmpty(List<?> list) { return list != null && !list.isEmpty(); }
    private boolean containsIgnoreCase(List<String> list, String value) {
        if (value == null) return false;
        return list.stream().anyMatch(x -> x != null && x.equalsIgnoreCase(value));
    }
    private String s(String v) { return v == null ? "" : v; }
}
