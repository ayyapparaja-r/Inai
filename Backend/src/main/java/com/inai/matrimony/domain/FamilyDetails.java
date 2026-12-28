package com.inai.matrimony.domain;

public class FamilyDetails {
    private String familyType;
    private String familyValues;
    private String familyStatus;
    private String fatherOccupation;
    private String motherOccupation;
    private Integer brothersCount = 0;
    private Integer sistersCount = 0;
    private Integer marriedBrothers = 0;
    private Integer marriedSisters = 0;
    private String nativePlace;
    private String aboutFamily;

    public FamilyDetails() {}

    public String getFamilyType() { return familyType; }
    public void setFamilyType(String familyType) { this.familyType = familyType; }

    public String getFamilyValues() { return familyValues; }
    public void setFamilyValues(String familyValues) { this.familyValues = familyValues; }

    public String getFamilyStatus() { return familyStatus; }
    public void setFamilyStatus(String familyStatus) { this.familyStatus = familyStatus; }

    public String getFatherOccupation() { return fatherOccupation; }
    public void setFatherOccupation(String fatherOccupation) { this.fatherOccupation = fatherOccupation; }

    public String getMotherOccupation() { return motherOccupation; }
    public void setMotherOccupation(String motherOccupation) { this.motherOccupation = motherOccupation; }

    public Integer getBrothersCount() { return brothersCount; }
    public void setBrothersCount(Integer brothersCount) { this.brothersCount = brothersCount; }

    public Integer getSistersCount() { return sistersCount; }
    public void setSistersCount(Integer sistersCount) { this.sistersCount = sistersCount; }

    public Integer getMarriedBrothers() { return marriedBrothers; }
    public void setMarriedBrothers(Integer marriedBrothers) { this.marriedBrothers = marriedBrothers; }

    public Integer getMarriedSisters() { return marriedSisters; }
    public void setMarriedSisters(Integer marriedSisters) { this.marriedSisters = marriedSisters; }

    public String getNativePlace() { return nativePlace; }
    public void setNativePlace(String nativePlace) { this.nativePlace = nativePlace; }

    public String getAboutFamily() { return aboutFamily; }
    public void setAboutFamily(String aboutFamily) { this.aboutFamily = aboutFamily; }
}
