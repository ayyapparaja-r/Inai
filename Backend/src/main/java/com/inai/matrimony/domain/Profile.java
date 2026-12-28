package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.Gender;
import com.inai.matrimony.domain.DomainEnums.MaritalStatus;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Document(collection = "profiles")
@CompoundIndex(name = "idx_profile_search", def = "{'gender': 1, 'religion': 1, 'motherTongue': 1, 'city': 1}")
public class Profile {
    @Id
    private String id;

    @Indexed(unique = true)
    private String userId;

    @Indexed(unique = true)
    private String profileCode;

    private String fullName;
    private String profileCreatedBy = "SELF";
    private Gender gender;
    private LocalDate dateOfBirth;
    private Integer heightCm;
    private MaritalStatus maritalStatus = MaritalStatus.NEVER_MARRIED;

    @Indexed
    private String religion;
    private String community;
    private String subCommunity;

    @Indexed
    private String motherTongue;

    private Map<String, Object> religionDetails = new HashMap<>();

    private String education;
    private String college;
    private String occupation;
    private String employer;
    private Long annualIncomeInr;
    private String city;
    private String state;
    private String country = "India";
    private String diet = "VEGETARIAN";
    private String smoking = "NO";
    private String drinking = "NO";
    private String bio;

    private FamilyDetails familyDetails = new FamilyDetails();
    private List<PhotoItem> photos = new ArrayList<>();
    private PartnerPreferences partnerPreferences = new PartnerPreferences();

    private int completionPercent;
    private ModerationStatus moderationStatus = ModerationStatus.APPROVED;
    private boolean profileHidden;
    private Instant createdAt;
    private Instant updatedAt;

    public Profile() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getProfileCode() { return profileCode; }
    public void setProfileCode(String profileCode) { this.profileCode = profileCode; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getProfileCreatedBy() { return profileCreatedBy; }
    public void setProfileCreatedBy(String profileCreatedBy) { this.profileCreatedBy = profileCreatedBy; }

    public Gender getGender() { return gender; }
    public void setGender(Gender gender) { this.gender = gender; }

    public LocalDate getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }

    public Integer getHeightCm() { return heightCm; }
    public void setHeightCm(Integer heightCm) { this.heightCm = heightCm; }

    public MaritalStatus getMaritalStatus() { return maritalStatus; }
    public void setMaritalStatus(MaritalStatus maritalStatus) { this.maritalStatus = maritalStatus; }

    public String getReligion() { return religion; }
    public void setReligion(String religion) { this.religion = religion; }

    public String getCommunity() { return community; }
    public void setCommunity(String community) { this.community = community; }

    public String getSubCommunity() { return subCommunity; }
    public void setSubCommunity(String subCommunity) { this.subCommunity = subCommunity; }

    public String getMotherTongue() { return motherTongue; }
    public void setMotherTongue(String motherTongue) { this.motherTongue = motherTongue; }

    public Map<String, Object> getReligionDetails() { return religionDetails; }
    public void setReligionDetails(Map<String, Object> religionDetails) {
        this.religionDetails = religionDetails != null ? religionDetails : new HashMap<>();
    }

    public String getEducation() { return education; }
    public void setEducation(String education) { this.education = education; }

    public String getCollege() { return college; }
    public void setCollege(String college) { this.college = college; }

    public String getOccupation() { return occupation; }
    public void setOccupation(String occupation) { this.occupation = occupation; }

    public String getEmployer() { return employer; }
    public void setEmployer(String employer) { this.employer = employer; }

    public Long getAnnualIncomeInr() { return annualIncomeInr; }
    public void setAnnualIncomeInr(Long annualIncomeInr) { this.annualIncomeInr = annualIncomeInr; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getState() { return state; }
    public void setState(String state) { this.state = state; }

    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }

    public String getDiet() { return diet; }
    public void setDiet(String diet) { this.diet = diet; }

    public String getSmoking() { return smoking; }
    public void setSmoking(String smoking) { this.smoking = smoking; }

    public String getDrinking() { return drinking; }
    public void setDrinking(String drinking) { this.drinking = drinking; }

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public FamilyDetails getFamilyDetails() { return familyDetails; }
    public void setFamilyDetails(FamilyDetails familyDetails) {
        this.familyDetails = familyDetails != null ? familyDetails : new FamilyDetails();
    }

    public List<PhotoItem> getPhotos() { return photos; }
    public void setPhotos(List<PhotoItem> photos) {
        this.photos = photos != null ? photos : new ArrayList<>();
    }

    public PartnerPreferences getPartnerPreferences() { return partnerPreferences; }
    public void setPartnerPreferences(PartnerPreferences partnerPreferences) {
        this.partnerPreferences = partnerPreferences != null ? partnerPreferences : new PartnerPreferences();
    }

    public int getCompletionPercent() { return completionPercent; }
    public void setCompletionPercent(int completionPercent) { this.completionPercent = completionPercent; }

    public ModerationStatus getModerationStatus() { return moderationStatus; }
    public void setModerationStatus(ModerationStatus moderationStatus) { this.moderationStatus = moderationStatus; }

    public boolean isProfileHidden() { return profileHidden; }
    public void setProfileHidden(boolean profileHidden) { this.profileHidden = profileHidden; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
