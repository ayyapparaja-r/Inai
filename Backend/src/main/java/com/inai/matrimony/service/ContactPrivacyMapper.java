package com.inai.matrimony.service;

import com.inai.matrimony.domain.ContactSharePermission;
import com.inai.matrimony.domain.DomainEnums.ContactRequestStatus;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.FamilyDetails;
import com.inai.matrimony.domain.PhotoItem;
import com.inai.matrimony.domain.PartnerPreferences;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.ProfileDtos.FamilyDetailsDto;
import com.inai.matrimony.dto.ProfileDtos.PartnerPreferencesDto;
import com.inai.matrimony.dto.ProfileDtos.PhotoItemDto;
import com.inai.matrimony.dto.ProfileDtos.ProfileDetailDto;
import com.inai.matrimony.repository.ContactShareStore;
import com.inai.matrimony.repository.UserStore;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.Period;
import java.util.List;
import java.util.Optional;

@Service
public class ContactPrivacyMapper {
    public static final String MASKED_EMAIL = "x***@***.com";

    private final ContactShareStore contactShareStore;
    private final UserStore userStore;

    public ContactPrivacyMapper(ContactShareStore contactShareStore, UserStore userStore) {
        this.contactShareStore = contactShareStore;
        this.userStore = userStore;
    }

    public String maskPhone(User owner) {
        String cc = (owner != null && owner.getCountryCode() != null && !owner.getCountryCode().isBlank())
                ? owner.getCountryCode() : "+91";
        return cc + " XXXXX XXXXX";
    }

    public boolean isContactVisible(String viewerUserId, String ownerUserId) {
        if (viewerUserId == null || ownerUserId == null) return false;
        if (viewerUserId.equals(ownerUserId)) return true;
        return contactShareStore.findByOwnerAndRequester(ownerUserId, viewerUserId)
                .map(p -> p.getStatus() == ContactRequestStatus.APPROVED)
                .orElse(false);
    }

    public ProfileDetailDto toDetailDto(Profile profile,
                                        String viewerUserId,
                                        boolean viewerIsAdmin,
                                        boolean shortlisted,
                                        String interestStatus) {
        Optional<User> ownerOpt = userStore.findById(profile.getUserId());
        User owner = ownerOpt.orElse(null);
        boolean isOwner = viewerUserId != null && viewerUserId.equals(profile.getUserId());

        String maskedPhone = maskPhone(owner);
        String maskedEmail = MASKED_EMAIL;

        boolean contactVisible = false;
        String phoneNumber = null;
        String email = null;
        String contactRequestStatus = "NONE";
        String contactRequestId = null;

        if (isOwner) {
            contactVisible = true;
            phoneNumber = owner != null ? owner.getMobileNumber() : null;
            email = owner != null ? owner.getEmail() : null;
            contactRequestStatus = "OWNER";
        } else if (viewerUserId != null) {
            Optional<ContactSharePermission> permOpt =
                    contactShareStore.findByOwnerAndRequester(profile.getUserId(), viewerUserId);
            if (permOpt.isPresent()) {
                ContactSharePermission perm = permOpt.get();
                contactRequestStatus = perm.getStatus().name();
                contactRequestId = perm.getId();
                if (perm.getStatus() == ContactRequestStatus.APPROVED && owner != null) {
                    contactVisible = true;
                    phoneNumber = owner.getMobileNumber();
                    email = owner.getEmail();
                }
            }
        }

        // Strict guarantee: if not explicitly visible, force both raw fields to null
        if (!contactVisible) {
            phoneNumber = null;
            email = null;
        }

        List<PhotoItemDto> photoDtos = profile.getPhotos().stream()
                .filter(p -> isOwner || viewerIsAdmin || p.getModerationStatus() == ModerationStatus.APPROVED)
                .map(this::toPhotoDto)
                .toList();

        Integer age = computeAge(profile.getDateOfBirth());
        boolean verified = owner != null && owner.isDualVerified();

        return new ProfileDetailDto(
                profile.getProfileCode(),
                profile.getUserId(),
                profile.getFullName(),
                profile.getProfileCreatedBy(),
                profile.getGender(),
                profile.getDateOfBirth(),
                age,
                profile.getHeightCm(),
                profile.getMaritalStatus(),
                profile.getReligion(),
                profile.getCommunity(),
                profile.getSubCommunity(),
                profile.getMotherTongue(),
                profile.getReligionDetails(),
                profile.getEducation(),
                profile.getCollege(),
                profile.getOccupation(),
                profile.getEmployer(),
                profile.getAnnualIncomeInr(),
                profile.getCity(),
                profile.getState(),
                profile.getCountry(),
                profile.getDiet(),
                profile.getSmoking(),
                profile.getDrinking(),
                profile.getBio(),
                toFamilyDto(profile.getFamilyDetails()),
                photoDtos,
                toPreferencesDto(profile.getPartnerPreferences()),
                profile.getCompletionPercent(),
                profile.getModerationStatus(),
                verified,
                shortlisted,
                interestStatus,
                contactVisible,
                phoneNumber,
                email,
                maskedPhone,
                maskedEmail,
                contactRequestStatus,
                contactRequestId,
                profile.getUpdatedAt()
        );
    }

    public static Integer computeAge(LocalDate dob) {
        if (dob == null) return null;
        return Period.between(dob, LocalDate.now()).getYears();
    }

    private PhotoItemDto toPhotoDto(PhotoItem p) {
        return new PhotoItemDto(p.getId(), p.getUrl(), p.getCaption(), p.isPrimary(),
                p.getModerationStatus(), p.getRejectionReason(), p.getUploadedAt());
    }

    private FamilyDetailsDto toFamilyDto(FamilyDetails f) {
        if (f == null) return null;
        return new FamilyDetailsDto(f.getFamilyType(), f.getFamilyValues(), f.getFamilyStatus(),
                f.getFatherOccupation(), f.getMotherOccupation(), f.getBrothersCount(), f.getSistersCount(),
                f.getMarriedBrothers(), f.getMarriedSisters(), f.getNativePlace(), f.getAboutFamily());
    }

    private PartnerPreferencesDto toPreferencesDto(PartnerPreferences p) {
        if (p == null) return null;
        return new PartnerPreferencesDto(p.getMinAge(), p.getMaxAge(), p.getMinHeightCm(), p.getMaxHeightCm(),
                p.getReligions(), p.getCommunities(), p.getMotherTongues(), p.getEducations(),
                p.getCities(), p.getMaritalStatuses(), p.getDietPreference(), p.getNotes());
    }
}
