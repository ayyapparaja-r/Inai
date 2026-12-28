package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.Gender;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.FamilyDetails;
import com.inai.matrimony.domain.Interest;
import com.inai.matrimony.domain.PartnerPreferences;
import com.inai.matrimony.domain.PhotoItem;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.ShortlistView;
import com.inai.matrimony.dto.ProfileDtos.FamilyDetailsDto;
import com.inai.matrimony.dto.ProfileDtos.PartnerPreferencesDto;
import com.inai.matrimony.dto.ProfileDtos.PhotoItemDto;
import com.inai.matrimony.dto.ProfileDtos.PhotoUploadRequest;
import com.inai.matrimony.dto.ProfileDtos.ProfileDetailDto;
import com.inai.matrimony.dto.ProfileDtos.ProfileUpdateRequest;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.InterestStore;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.ShortlistViewStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.Period;
import java.util.Optional;
import java.util.UUID;

@Service
public class ProfileService {
    private final ProfileStore profileStore;
    private final ShortlistViewStore shortlistViewStore;
    private final InterestStore interestStore;
    private final ContactPrivacyMapper contactPrivacyMapper;
    private final NotificationService notificationService;

    public ProfileService(ProfileStore profileStore,
                          ShortlistViewStore shortlistViewStore,
                          InterestStore interestStore,
                          ContactPrivacyMapper contactPrivacyMapper,
                          NotificationService notificationService) {
        this.profileStore = profileStore;
        this.shortlistViewStore = shortlistViewStore;
        this.interestStore = interestStore;
        this.contactPrivacyMapper = contactPrivacyMapper;
        this.notificationService = notificationService;
    }

    public Profile getOrCreateOwnProfile(UserPrincipal principal) {
        return profileStore.findByUserId(principal.getUserId())
                .orElseGet(() -> {
                    Profile p = new Profile();
                    p.setUserId(principal.getUserId());
                    p.setProfileCode(principal.getProfileCode());
                    p.setModerationStatus(ModerationStatus.APPROVED);
                    p.setCreatedAt(Instant.now());
                    p.setUpdatedAt(Instant.now());
                    return profileStore.save(p);
                });
    }

    public ProfileDetailDto getMyProfile(UserPrincipal principal) {
        Profile profile = getOrCreateOwnProfile(principal);
        return contactPrivacyMapper.toDetailDto(profile, principal.getUserId(), false, false, "NONE");
    }

    public ProfileDetailDto updateMyProfile(UserPrincipal principal, ProfileUpdateRequest req) {
        Profile profile = getOrCreateOwnProfile(principal);

        Gender effectiveGender = req.gender() != null ? req.gender() : profile.getGender();
        LocalDate effectiveDob = req.dateOfBirth() != null ? req.dateOfBirth() : profile.getDateOfBirth();
        validateLegalAge(effectiveGender, effectiveDob);

        if (req.fullName() != null) profile.setFullName(req.fullName().trim());
        if (req.profileCreatedBy() != null) profile.setProfileCreatedBy(req.profileCreatedBy().trim());
        if (req.gender() != null) profile.setGender(req.gender());
        if (req.dateOfBirth() != null) profile.setDateOfBirth(req.dateOfBirth());
        if (req.heightCm() != null) profile.setHeightCm(req.heightCm());
        if (req.maritalStatus() != null) profile.setMaritalStatus(req.maritalStatus());
        if (req.religion() != null) profile.setReligion(req.religion().trim().toUpperCase());
        if (req.community() != null) profile.setCommunity(req.community().trim());
        if (req.subCommunity() != null) profile.setSubCommunity(req.subCommunity().trim());
        if (req.motherTongue() != null) profile.setMotherTongue(req.motherTongue().trim().toLowerCase());
        if (req.religionDetails() != null) profile.setReligionDetails(req.religionDetails());
        if (req.education() != null) profile.setEducation(req.education().trim());
        if (req.college() != null) profile.setCollege(req.college().trim());
        if (req.occupation() != null) profile.setOccupation(req.occupation().trim());
        if (req.employer() != null) profile.setEmployer(req.employer().trim());
        if (req.annualIncomeInr() != null) profile.setAnnualIncomeInr(req.annualIncomeInr());
        if (req.city() != null) profile.setCity(req.city().trim());
        if (req.state() != null) profile.setState(req.state().trim());
        if (req.country() != null) profile.setCountry(req.country().trim());
        if (req.diet() != null) profile.setDiet(req.diet().trim().toUpperCase());
        if (req.smoking() != null) profile.setSmoking(req.smoking().trim().toUpperCase());
        if (req.drinking() != null) profile.setDrinking(req.drinking().trim().toUpperCase());
        if (req.bio() != null) profile.setBio(req.bio().trim());
        if (req.profileHidden() != null) profile.setProfileHidden(req.profileHidden());

        if (req.familyDetails() != null) {
            FamilyDetailsDto f = req.familyDetails();
            FamilyDetails target = profile.getFamilyDetails() != null ? profile.getFamilyDetails() : new FamilyDetails();
            if (f.familyType() != null) target.setFamilyType(f.familyType());
            if (f.familyValues() != null) target.setFamilyValues(f.familyValues());
            if (f.familyStatus() != null) target.setFamilyStatus(f.familyStatus());
            if (f.fatherOccupation() != null) target.setFatherOccupation(f.fatherOccupation());
            if (f.motherOccupation() != null) target.setMotherOccupation(f.motherOccupation());
            if (f.brothersCount() != null) target.setBrothersCount(f.brothersCount());
            if (f.sistersCount() != null) target.setSistersCount(f.sistersCount());
            if (f.marriedBrothers() != null) target.setMarriedBrothers(f.marriedBrothers());
            if (f.marriedSisters() != null) target.setMarriedSisters(f.marriedSisters());
            if (f.nativePlace() != null) target.setNativePlace(f.nativePlace());
            if (f.aboutFamily() != null) target.setAboutFamily(f.aboutFamily());
            profile.setFamilyDetails(target);
        }

        if (req.partnerPreferences() != null) {
            PartnerPreferencesDto p = req.partnerPreferences();
            PartnerPreferences target = profile.getPartnerPreferences() != null
                    ? profile.getPartnerPreferences() : new PartnerPreferences();
            if (p.minAge() != null) target.setMinAge(p.minAge());
            if (p.maxAge() != null) target.setMaxAge(p.maxAge());
            if (p.minHeightCm() != null) target.setMinHeightCm(p.minHeightCm());
            if (p.maxHeightCm() != null) target.setMaxHeightCm(p.maxHeightCm());
            if (p.religions() != null) target.setReligions(p.religions());
            if (p.communities() != null) target.setCommunities(p.communities());
            if (p.motherTongues() != null) target.setMotherTongues(p.motherTongues());
            if (p.educations() != null) target.setEducations(p.educations());
            if (p.cities() != null) target.setCities(p.cities());
            if (p.maritalStatuses() != null) target.setMaritalStatuses(p.maritalStatuses());
            if (p.dietPreference() != null) target.setDietPreference(p.dietPreference());
            if (p.notes() != null) target.setNotes(p.notes());
            profile.setPartnerPreferences(target);
        }

        profile.setCompletionPercent(calculateCompletion(profile));
        profile.setUpdatedAt(Instant.now());
        profile = profileStore.save(profile);

        return contactPrivacyMapper.toDetailDto(profile, principal.getUserId(), false, false, "NONE");
    }

    public PhotoItemDto uploadPhoto(UserPrincipal principal, PhotoUploadRequest req) {
        Profile profile = getOrCreateOwnProfile(principal);
        PhotoItem item = new PhotoItem();
        item.setId("PH-" + UUID.randomUUID().toString().substring(0, 8));
        item.setUrl(req.url().trim());
        item.setCaption(req.caption());
        boolean makePrimary = Boolean.TRUE.equals(req.primary()) || profile.getPhotos().isEmpty();
        if (makePrimary) {
            profile.getPhotos().forEach(p -> p.setPrimary(false));
        }
        item.setPrimary(makePrimary);
        item.setModerationStatus(ModerationStatus.PENDING);
        item.setUploadedAt(Instant.now());
        profile.getPhotos().add(item);
        profile.setCompletionPercent(calculateCompletion(profile));
        profile.setUpdatedAt(Instant.now());
        profileStore.save(profile);

        return new PhotoItemDto(item.getId(), item.getUrl(), item.getCaption(), item.isPrimary(),
                item.getModerationStatus(), item.getRejectionReason(), item.getUploadedAt());
    }

    public ProfileDetailDto getProfileByCode(UserPrincipal viewer, String profileCode) {
        Profile target = profileStore.findByProfileCodeIgnoreCase(profileCode)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "PROFILE_NOT_FOUND", "profile.not_found"));

        boolean isOwner = viewer.getUserId().equals(target.getUserId());
        boolean isAdmin = viewer.getRole() != com.inai.matrimony.domain.DomainEnums.Role.USER;

        if (!isOwner && !isAdmin) {
            recordVisit(viewer, target);
        }

        boolean shortlisted = shortlistViewStore.findByActorAndTarget(viewer.getUserId(), target.getUserId())
                .map(ShortlistView::isShortlisted).orElse(false);

        String interestStatus = resolveInterestStatus(viewer.getUserId(), target.getUserId());

        return contactPrivacyMapper.toDetailDto(target, viewer.getUserId(), isAdmin, shortlisted, interestStatus);
    }

    public String resolveInterestStatus(String viewerUserId, String targetUserId) {
        Optional<Interest> sent = interestStore.findBySenderAndReceiver(viewerUserId, targetUserId);
        if (sent.isPresent()) {
            return sent.get().getStatus().name();
        }
        Optional<Interest> received = interestStore.findBySenderAndReceiver(targetUserId, viewerUserId);
        if (received.isPresent()) {
            return "RECEIVED_" + received.get().getStatus().name();
        }
        return "NONE";
    }

    public static void validateLegalAge(Gender gender, LocalDate dob) {
        if (gender == null || dob == null) return;
        int age = Period.between(dob, LocalDate.now()).getYears();
        if (gender == Gender.FEMALE && age < 18) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_AGE", "profile.age.invalid_female");
        }
        if (gender == Gender.MALE && age < 21) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_AGE", "profile.age.invalid_male");
        }
    }

    public static int calculateCompletion(Profile p) {
        int score = 10;
        if (nonBlank(p.getFullName())) score += 8;
        if (p.getGender() != null) score += 5;
        if (p.getDateOfBirth() != null) score += 7;
        if (p.getHeightCm() != null) score += 5;
        if (nonBlank(p.getReligion())) score += 6;
        if (nonBlank(p.getCommunity())) score += 4;
        if (nonBlank(p.getMotherTongue())) score += 5;
        if (nonBlank(p.getEducation())) score += 6;
        if (nonBlank(p.getOccupation())) score += 6;
        if (p.getAnnualIncomeInr() != null) score += 4;
        if (nonBlank(p.getCity())) score += 5;
        if (nonBlank(p.getBio())) score += 6;
        if (p.getReligionDetails() != null && !p.getReligionDetails().isEmpty()) score += 5;
        if (p.getFamilyDetails() != null && nonBlank(p.getFamilyDetails().getFamilyType())) score += 8;
        if (p.getPhotos() != null && !p.getPhotos().isEmpty()) score += 10;
        return Math.min(100, score);
    }

    private void recordVisit(UserPrincipal viewer, Profile target) {
        Instant now = Instant.now();
        ShortlistView sv = shortlistViewStore.findByActorAndTarget(viewer.getUserId(), target.getUserId())
                .orElseGet(() -> {
                    ShortlistView created = new ShortlistView();
                    created.setActorUserId(viewer.getUserId());
                    created.setTargetUserId(target.getUserId());
                    created.setTargetProfileCode(target.getProfileCode());
                    created.setShortlisted(false);
                    created.setViewCount(0);
                    return created;
                });
        boolean firstVisit = sv.getViewCount() == 0;
        sv.setViewCount(sv.getViewCount() + 1);
        sv.setLastViewedAt(now);
        shortlistViewStore.save(sv);

        if (firstVisit) {
            notificationService.notify(
                    target.getUserId(),
                    NotificationType.PROFILE_VIEWED,
                    "New Profile Visitor",
                    "Member " + viewer.getProfileCode() + " viewed your profile.",
                    sv.getId(),
                    viewer.getProfileCode()
            );
        }
    }

    private static boolean nonBlank(String s) {
        return s != null && !s.isBlank();
    }
}
