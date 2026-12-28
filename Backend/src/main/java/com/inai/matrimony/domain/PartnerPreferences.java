package com.inai.matrimony.domain;

import java.util.ArrayList;
import java.util.List;

public class PartnerPreferences {
    private Integer minAge = 21;
    private Integer maxAge = 35;
    private Integer minHeightCm = 150;
    private Integer maxHeightCm = 195;
    private List<String> religions = new ArrayList<>();
    private List<String> communities = new ArrayList<>();
    private List<String> motherTongues = new ArrayList<>();
    private List<String> educations = new ArrayList<>();
    private List<String> cities = new ArrayList<>();
    private List<String> maritalStatuses = new ArrayList<>();
    private String dietPreference;
    private String notes;

    public PartnerPreferences() {}

    public Integer getMinAge() { return minAge; }
    public void setMinAge(Integer minAge) { this.minAge = minAge; }

    public Integer getMaxAge() { return maxAge; }
    public void setMaxAge(Integer maxAge) { this.maxAge = maxAge; }

    public Integer getMinHeightCm() { return minHeightCm; }
    public void setMinHeightCm(Integer minHeightCm) { this.minHeightCm = minHeightCm; }

    public Integer getMaxHeightCm() { return maxHeightCm; }
    public void setMaxHeightCm(Integer maxHeightCm) { this.maxHeightCm = maxHeightCm; }

    public List<String> getReligions() { return religions; }
    public void setReligions(List<String> religions) { this.religions = religions != null ? religions : new ArrayList<>(); }

    public List<String> getCommunities() { return communities; }
    public void setCommunities(List<String> communities) { this.communities = communities != null ? communities : new ArrayList<>(); }

    public List<String> getMotherTongues() { return motherTongues; }
    public void setMotherTongues(List<String> motherTongues) { this.motherTongues = motherTongues != null ? motherTongues : new ArrayList<>(); }

    public List<String> getEducations() { return educations; }
    public void setEducations(List<String> educations) { this.educations = educations != null ? educations : new ArrayList<>(); }

    public List<String> getCities() { return cities; }
    public void setCities(List<String> cities) { this.cities = cities != null ? cities : new ArrayList<>(); }

    public List<String> getMaritalStatuses() { return maritalStatuses; }
    public void setMaritalStatuses(List<String> maritalStatuses) { this.maritalStatuses = maritalStatuses != null ? maritalStatuses : new ArrayList<>(); }

    public String getDietPreference() { return dietPreference; }
    public void setDietPreference(String dietPreference) { this.dietPreference = dietPreference; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
