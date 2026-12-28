package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.Gender;
import com.inai.matrimony.domain.DomainEnums.MaritalStatus;
import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.DomainEnums.ReportTargetType;
import com.inai.matrimony.domain.DomainEnums.Role;
import com.inai.matrimony.domain.FamilyDetails;
import com.inai.matrimony.domain.MasterDataItem;
import com.inai.matrimony.domain.PartnerPreferences;
import com.inai.matrimony.domain.PhotoItem;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.repository.MasterDataStore;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.ReportStore;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.service.ProfileService;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
@org.springframework.context.annotation.Profile({"mock", "dev"})
public class MockDataSeeder implements ApplicationRunner {
    private final UserStore userStore;
    private final ProfileStore profileStore;
    private final MasterDataStore masterDataStore;
    private final ReportStore reportStore;
    private final PasswordEncoder passwordEncoder;

    public MockDataSeeder(UserStore userStore,
                          ProfileStore profileStore,
                          MasterDataStore masterDataStore,
                          ReportStore reportStore,
                          PasswordEncoder passwordEncoder) {
        this.userStore = userStore;
        this.profileStore = profileStore;
        this.masterDataStore = masterDataStore;
        this.reportStore = reportStore;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (!userStore.findAll().isEmpty()) {
            return;
        }
        seedAdmins();
        seedMasterData();
        seedProfiles();
        seedSampleReport();
    }

    private void seedAdmins() {
        createAdmin("admin@inaimatrimony.com", "9000000001", "Admin@12345", Role.SUPER_ADMIN, "AD001");
        createAdmin("mod@inaimatrimony.com", "9000000002", "Mod@12345", Role.MODERATOR, "AD002");
        createAdmin("support@inaimatrimony.com", "9000000003", "Support@12345", Role.SUPPORT_AGENT, "AD003");
    }

    private void createAdmin(String email, String mobile, String rawPassword, Role role, String code) {
        Instant now = Instant.now();
        User u = new User();
        u.setEmail(email);
        u.setMobileNumber(mobile);
        u.setCountryCode("+91");
        u.setPasswordHash(passwordEncoder.encode(rawPassword));
        u.setRole(role);
        u.setStatus(AccountStatus.ACTIVE);
        u.setMobileVerified(true);
        u.setEmailVerified(true);
        u.setPreferredLanguage("en");
        u.setProfileCode(code);
        u.setCreatedAt(now);
        u.setUpdatedAt(now);
        userStore.save(u);
    }

    private void seedProfiles() {
        String memberHash = passwordEncoder.encode("User@12345");

        seedMember(memberHash, "IM10001", "priya.nair@example.com", "9840110001", "ml",
                "Priya Nair", Gender.FEMALE, LocalDate.of(1996, 4, 18), 165,
                "HINDU", "Nair", "Kiriyathil", "ml",
                Map.of("rasi", "ROHINI".equals("ROHINI") ? "VRISHABHA" : "", "nakshatra", "ROHINI", "gothram", "Bharadwaja", "dosham", "NO", "birthTime", "06:45 AM", "birthPlace", "Kochi"),
                "M.Tech", "NIT Calicut", "Senior Product Manager", "Infosys", 2400000L,
                "Kochi", "Kerala", "VEGETARIAN",
                "Warm, family-oriented product manager who loves Carnatic music, classical dance, and weekend trips to Munnar.",
                family("NUCLEAR", "TRADITIONAL", "UPPER_MIDDLE", "Retired Bank Manager", "School Principal", 1, 0, "Thrissur"),
                List.of(
                        photo("PH-10001-1", "https://placehold.co/600x750/6A1B4D/FFFFFF?text=Priya+Nair", "Traditional silk saree portrait", true, ModerationStatus.APPROVED),
                        photo("PH-10001-2", "https://placehold.co/600x750/8C2D5F/FFFFFF?text=Priya+Family", "Onam celebration", false, ModerationStatus.PENDING)
                ),
                prefs(27, 33, 170, 190, List.of("HINDU"), List.of("ml", "ta"), List.of("Kochi", "Bengaluru", "Chennai"), "VEGETARIAN"));

        seedMember(memberHash, "IM10002", "arjun.selvam@example.com", "9840110002", "ta",
                "Arjun Selvam", Gender.MALE, LocalDate.of(1994, 8, 25), 178,
                "HINDU", "Mudaliar", "Arcot", "ta",
                Map.of("rasi", "TULA", "nakshatra", "SWATI", "gothram", "Kashyapa", "dosham", "NO", "birthTime", "09:15 AM", "birthPlace", "Chennai"),
                "MBA", "IIM Kozhikode", "Staff Software Architect", "Zoho Corp", 3800000L,
                "Chennai", "Tamil Nadu", "VEGETARIAN",
                "Grounded technologist balancing modern career ambitions with deep respect for Tamil family traditions and temple heritage.",
                family("JOINT", "TRADITIONAL", "AFFLUENT", "Civil Engineer", "Homemaker", 0, 1, "Coimbatore"),
                List.of(
                        photo("PH-10002-1", "https://placehold.co/600x750/5A1846/FFFFFF?text=Arjun+Selvam", "Formal portrait", true, ModerationStatus.APPROVED)
                ),
                prefs(24, 30, 155, 172, List.of("HINDU"), List.of("ta", "ml", "te"), List.of("Chennai", "Bengaluru", "Kochi"), "VEGETARIAN"));

        seedMember(memberHash, "IM10003", "ananya.sharma@example.com", "9840110003", "hi",
                "Ananya Sharma", Gender.FEMALE, LocalDate.of(1997, 1, 12), 162,
                "HINDU", "Brahmin", "Gaur", "hi",
                Map.of("rasi", "KANYA", "nakshatra", "HASTA", "gothram", "Vashishtha", "dosham", "NO", "manglik", "NO", "birthTime", "11:20 AM", "birthPlace", "Jaipur"),
                "MD", "AIIMS Delhi", "Pediatric Resident", "Apollo Hospitals", 2100000L,
                "New Delhi", "Delhi", "VEGETARIAN",
                "Dedicated doctor who enjoys literature, classical Hindustani ragas, and spending quiet evenings with family.",
                family("NUCLEAR", "MODERATE", "UPPER_MIDDLE", "Chartered Accountant", "University Professor", 0, 1, "Jaipur"),
                List.of(
                        photo("PH-10003-1", "https://placehold.co/600x750/7B1F4B/FFFFFF?text=Ananya+Sharma", "Festive portrait", true, ModerationStatus.APPROVED),
                        photo("PH-10003-2", "https://placehold.co/600x750/A03263/FFFFFF?text=Ananya+Casual", "Outdoor garden photo", false, ModerationStatus.PENDING)
                ),
                prefs(27, 34, 170, 192, List.of("HINDU"), List.of("hi"), List.of("New Delhi", "Mumbai", "Bengaluru"), "VEGETARIAN"));

        seedMember(memberHash, "IM10004", "mohammed.farhan@example.com", "9840110004", "hi",
                "Mohammed Farhan", Gender.MALE, LocalDate.of(1993, 11, 5), 180,
                "MUSLIM", "Sunni", "Syed", "hi",
                Map.of("sect", "Sunni", "namaz", "Regularly", "religiousValues", "Practicing & Moderate", "nativeAncestry", "Hyderabad"),
                "B.Tech", "IIT Hyderabad", "Principal Data Scientist", "Microsoft", 4500000L,
                "Hyderabad", "Telangana", "HALAL",
                "Warm, respectful professional valuing kindness, education, family bonds, and community service.",
                family("JOINT", "TRADITIONAL", "AFFLUENT", "Business Owner", "Homemaker", 1, 1, "Hyderabad"),
                List.of(
                        photo("PH-10004-1", "https://placehold.co/600x750/1F5E5B/FFFFFF?text=Mohammed+Farhan", "Sherwani portrait", true, ModerationStatus.APPROVED)
                ),
                prefs(23, 30, 155, 175, List.of("MUSLIM"), List.of("hi", "te"), List.of("Hyderabad", "Bengaluru", "Mumbai"), "HALAL"));

        seedMember(memberHash, "IM10005", "grace.thomas@example.com", "9840110005", "ml",
                "Grace Thomas", Gender.FEMALE, LocalDate.of(1996, 9, 30), 166,
                "CHRISTIAN", "Syrian Christian", "Mar Thoma", "ml",
                Map.of("denomination", "Mar Thoma", "parish", "St. Thomas Cathedral, Kochi", "baptismCompleted", "YES", "familyParish", "Kottayam"),
                "M.Sc", "St. Stephen's College", "UX Design Lead", "Razorpay", 2800000L,
                "Bengaluru", "Karnataka", "NON_VEGETARIAN",
                "Empathetic designer rooted in faith, choir music, baking, and thoughtful conversations over filter coffee.",
                family("NUCLEAR", "MODERATE", "UPPER_MIDDLE", "Surgeon", "Nurse Supervisor", 1, 0, "Kottayam"),
                List.of(
                        photo("PH-10005-1", "https://placehold.co/600x750/3E356B/FFFFFF?text=Grace+Thomas", "Sunday portrait", true, ModerationStatus.APPROVED)
                ),
                prefs(26, 33, 170, 190, List.of("CHRISTIAN"), List.of("ml", "en"), List.of("Bengaluru", "Kochi", "Chennai"), null));

        seedMember(memberHash, "IM10006", "harpreet.singh@example.com", "9840110006", "hi",
                "Harpreet Singh", Gender.MALE, LocalDate.of(1994, 3, 14), 183,
                "SIKH", "Jat Sikh", "Gill", "hi",
                Map.of("amritdhari", "NO", "gursikh", "Practicing", "gurdwara", "Chandigarh Sector 34", "turban", "YES"),
                "MBA", "ISB Hyderabad", "Investment Associate", "Sequoia Peak", 5200000L,
                "Mumbai", "Maharashtra", "NON_VEGETARIAN",
                "Cheerful, grounded professional passionate about seva, marathon running, and bringing families together.",
                family("NUCLEAR", "TRADITIONAL", "AFFLUENT", "Industrialist", "Interior Designer", 0, 1, "Chandigarh"),
                List.of(
                        photo("PH-10006-1", "https://placehold.co/600x750/8A4B08/FFFFFF?text=Harpreet+Singh", "Turban formal portrait", true, ModerationStatus.APPROVED),
                        photo("PH-10006-2", "https://placehold.co/600x750/A56318/FFFFFF?text=Harpreet+Event", "Wedding reception photo", false, ModerationStatus.PENDING)
                ),
                prefs(23, 30, 158, 176, List.of("SIKH", "HINDU"), List.of("hi"), List.of("Mumbai", "New Delhi", "Chandigarh"), null));

        seedMember(memberHash, "IM10007", "kavya.reddy@example.com", "9840110007", "te",
                "Kavya Reddy", Gender.FEMALE, LocalDate.of(1995, 12, 8), 163,
                "HINDU", "Reddy", "Motati", "te",
                Map.of("rasi", "DHANU", "nakshatra", "MULA", "gothram", "Paidi Pala", "dosham", "NO", "birthTime", "07:10 PM", "birthPlace", "Vijayawada"),
                "MS", "Georgia Tech", "Lead Cloud Engineer", "Google India", 4200000L,
                "Hyderabad", "Telangana", "VEGETARIAN",
                "Curious engineer who loves Kuchipudi dance, Telugu poetry, and cooking traditional Andhra meals with family.",
                family("NUCLEAR", "MODERATE", "AFFLUENT", "Agri-Business Director", "Architect", 1, 0, "Vijayawada"),
                List.of(
                        photo("PH-10007-1", "https://placehold.co/600x750/6A1B4D/FFFFFF?text=Kavya+Reddy", "Kanjivaram saree portrait", true, ModerationStatus.APPROVED)
                ),
                prefs(27, 34, 170, 190, List.of("HINDU"), List.of("te", "ta", "kn"), List.of("Hyderabad", "Bengaluru"), "VEGETARIAN"));

        seedMember(memberHash, "IM10008", "rishabh.jain@example.com", "9840110008", "kn",
                "Rishabh Jain", Gender.MALE, LocalDate.of(1995, 6, 22), 176,
                "JAIN", "Digambara", "Oswal", "kn",
                Map.of("sect", "Digambara", "dietDiscipline", "Pure Jain (No Onion/Garlic)", "gotra", "Bharadwaj", "temple", "Shravanabelagola"),
                "CA", "ICAI", "VP Finance", "Flipkart", 3600000L,
                "Bengaluru", "Karnataka", "JAIN_VEG",
                "Disciplined, kind-hearted Chartered Accountant who values ahimsa, simplicity, and close-knit family bonds.",
                family("JOINT", "TRADITIONAL", "AFFLUENT", "Jewellery Merchant", "Homemaker", 1, 1, "Mysuru"),
                List.of(
                        photo("PH-10008-1", "https://placehold.co/600x750/9E7B19/FFFFFF?text=Rishabh+Jain", "Traditional kurta portrait", true, ModerationStatus.APPROVED)
                ),
                prefs(24, 30, 155, 172, List.of("JAIN", "HINDU"), List.of("kn", "hi"), List.of("Bengaluru", "Mumbai"), "JAIN_VEG"));
    }

    private void seedMember(String passwordHash, String code, String email, String mobile, String lang,
                            String fullName, Gender gender, LocalDate dob, int heightCm,
                            String religion, String community, String subCommunity, String motherTongue,
                            Map<String, Object> religionDetails,
                            String education, String college, String occupation, String employer, long income,
                            String city, String state, String diet, String bio,
                            FamilyDetails familyDetails, List<PhotoItem> photos, PartnerPreferences prefs) {
        Instant now = Instant.now();
        User u = new User();
        u.setEmail(email);
        u.setMobileNumber(mobile);
        u.setCountryCode("+91");
        u.setPasswordHash(passwordHash);
        u.setRole(Role.USER);
        u.setStatus(AccountStatus.ACTIVE);
        u.setMobileVerified(true);
        u.setEmailVerified(true);
        u.setPreferredLanguage(lang);
        u.setProfileCode(code);
        u.setCreatedAt(now);
        u.setUpdatedAt(now);
        u = userStore.save(u);

        Profile p = new Profile();
        p.setUserId(u.getId());
        p.setProfileCode(code);
        p.setFullName(fullName);
        p.setProfileCreatedBy("SELF");
        p.setGender(gender);
        p.setDateOfBirth(dob);
        p.setHeightCm(heightCm);
        p.setMaritalStatus(MaritalStatus.NEVER_MARRIED);
        p.setReligion(religion);
        p.setCommunity(community);
        p.setSubCommunity(subCommunity);
        p.setMotherTongue(motherTongue);
        p.setReligionDetails(new LinkedHashMap<>(religionDetails));
        p.setEducation(education);
        p.setCollege(college);
        p.setOccupation(occupation);
        p.setEmployer(employer);
        p.setAnnualIncomeInr(income);
        p.setCity(city);
        p.setState(state);
        p.setCountry("India");
        p.setDiet(diet);
        p.setSmoking("NO");
        p.setDrinking("NO");
        p.setBio(bio);
        p.setFamilyDetails(familyDetails);
        p.getPhotos().addAll(photos);
        p.setPartnerPreferences(prefs);
        p.setCompletionPercent(ProfileService.calculateCompletion(p));
        p.setModerationStatus(ModerationStatus.APPROVED);
        p.setCreatedAt(now);
        p.setUpdatedAt(now);
        profileStore.save(p);
    }

    private FamilyDetails family(String type, String values, String status, String father, String mother,
                                 int brothers, int sisters, String nativePlace) {
        FamilyDetails f = new FamilyDetails();
        f.setFamilyType(type);
        f.setFamilyValues(values);
        f.setFamilyStatus(status);
        f.setFatherOccupation(father);
        f.setMotherOccupation(mother);
        f.setBrothersCount(brothers);
        f.setSistersCount(sisters);
        f.setNativePlace(nativePlace);
        f.setAboutFamily("Respectful, well-educated " + values.toLowerCase() + " family originally from " + nativePlace + ".");
        return f;
    }

    private PhotoItem photo(String id, String url, String caption, boolean primary, ModerationStatus status) {
        PhotoItem ph = new PhotoItem();
        ph.setId(id);
        ph.setUrl(url);
        ph.setCaption(caption);
        ph.setPrimary(primary);
        ph.setModerationStatus(status);
        ph.setUploadedAt(Instant.now());
        return ph;
    }

    private PartnerPreferences prefs(int minAge, int maxAge, int minH, int maxH,
                                     List<String> religions, List<String> tongues, List<String> cities, String diet) {
        PartnerPreferences pp = new PartnerPreferences();
        pp.setMinAge(minAge);
        pp.setMaxAge(maxAge);
        pp.setMinHeightCm(minH);
        pp.setMaxHeightCm(maxH);
        pp.setReligions(religions);
        pp.setMotherTongues(tongues);
        pp.setCities(cities);
        pp.setDietPreference(diet);
        return pp;
    }

    private void seedSampleReport() {
        User reporter = userStore.findByProfileCode("IM10001").orElse(null);
        AbuseReport r = new AbuseReport();
        r.setReporterUserId(reporter != null ? reporter.getId() : "seed-reporter");
        r.setReporterProfileCode("IM10001");
        r.setTargetType(ReportTargetType.PROFILE);
        r.setTargetProfileCode("IM10006");
        r.setTargetId("PH-10006-2");
        r.setReason("SUSPICIOUS_PHOTO");
        r.setDescription("Sample flagged photo awaiting moderation review.");
        r.setStatus(ReportStatus.OPEN);
        r.setCreatedAt(Instant.now());
        r.setUpdatedAt(Instant.now());
        reportStore.save(r);
    }

    private void seedMasterData() {
        // Supported languages
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "en", null, 1,
                lbl("English", "ஆங்கிலம்", "ఆంగ్లం", "ഇംഗ്ലീഷ്", "ಇಂಗ್ಲಿಷ್", "अंग्रेज़ी"));
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "ta", null, 2,
                lbl("Tamil", "தமிழ்", "తమిళం", "തമിഴ്", "ತಮಿಳು", "तमिल"));
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "te", null, 3,
                lbl("Telugu", "தெலுங்கு", "తెలుగు", "തെലുങ്ക്", "ತೆಲುಗು", "तेलुगु"));
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "ml", null, 4,
                lbl("Malayalam", "மலையாளம்", "మలయాళం", "മലയാളം", "ಮಲಯಾಳಂ", "मलयालम"));
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "kn", null, 5,
                lbl("Kannada", "கன்னடம்", "కన్నడ", "കന്നഡ", "ಕನ್ನಡ", "कन्नड़"));
        addMd(MasterDataCategory.SUPPORTED_LANGUAGE, "hi", null, 6,
                lbl("Hindi", "இந்தி", "హిందీ", "ഹിന്ദി", "ಹಿಂದಿ", "हिन्दी"));

        // Religions
        addMd(MasterDataCategory.RELIGION, "HINDU", null, 1,
                lbl("Hindu", "இந்து", "హిందూ", "ഹിന്ദു", "ಹಿಂದೂ", "हिंदू"));
        addMd(MasterDataCategory.RELIGION, "MUSLIM", null, 2,
                lbl("Muslim", "முஸ்லிம்", "ముస్లిం", "മുസ്ലിം", "ಮುಸ್ಲಿಂ", "मुस्लिम"));
        addMd(MasterDataCategory.RELIGION, "CHRISTIAN", null, 3,
                lbl("Christian", "கிறிஸ்தவர்", "క్రైస్తవ", "ക്രിസ്ത്യൻ", "ಕ್ರಿಶ್ಚಿಯನ್", "ईसाई"));
        addMd(MasterDataCategory.RELIGION, "SIKH", null, 4,
                lbl("Sikh", "சீக்கியர்", "సిక్కు", "സിഖ്", "ಸಿಖ್", "सिख"));
        addMd(MasterDataCategory.RELIGION, "JAIN", null, 5,
                lbl("Jain", "சமணர்", "జైన", "ജൈന", "ಜೈನ", "जैन"));
        addMd(MasterDataCategory.RELIGION, "BUDDHIST", null, 6,
                lbl("Buddhist", "பௌத்தர்", "బౌద్ధ", "ബുദ്ധ", "ಬೌದ್ಧ", "बौद्ध"));

        // Communities (with parentKey per religion)
        addMd(MasterDataCategory.COMMUNITY, "BRAHMIN", "HINDU", 1,
                lbl("Brahmin", "பிராமணர்", "బ్రాహ్మణ", "ബ്രാഹ്മണൻ", "ಬ್ರಾಹ್ಮಣ", "ब्राह्मण"));
        addMd(MasterDataCategory.COMMUNITY, "NAIR", "HINDU", 2,
                lbl("Nair", "நாயர்", "నాయర్", "നായർ", "ನಾಯರ್", "नायर"));
        addMd(MasterDataCategory.COMMUNITY, "MUDALIAR", "HINDU", 3,
                lbl("Mudaliar", "முதலியார்", "ముదలియార్", "മുതലിയാർ", "ಮುದಲಿಯಾರ್", "मुदलियार"));
        addMd(MasterDataCategory.COMMUNITY, "REDDY", "HINDU", 4,
                lbl("Reddy", "ரெட்டி", "రెడ్డి", "റെഡ്ഡി", "ರೆಡ್ಡಿ", "रेड्डी"));
        addMd(MasterDataCategory.COMMUNITY, "SUNNI", "MUSLIM", 1,
                lbl("Sunni", "சுன்னி", "సున్నీ", "സുന്നി", "ಸುನ್ನಿ", "सुन्नी"));
        addMd(MasterDataCategory.COMMUNITY, "SHIA", "MUSLIM", 2,
                lbl("Shia", "ஷியா", "షియా", "ഷിയ", "ಶಿಯಾ", "शिया"));
        addMd(MasterDataCategory.COMMUNITY, "SYRIAN_CHRISTIAN", "CHRISTIAN", 1,
                lbl("Syrian Christian", "சிரியன் கிறிஸ்தவர்", "సిరియన్ క్రిస్టియన్", "സുറിയാനി ക്രിസ്ത്യാനി", "ಸಿರಿಯನ್ ಕ್ರಿಶ್ಚಿಯನ್", "सीरियन ईसाई"));
        addMd(MasterDataCategory.COMMUNITY, "ROMAN_CATHOLIC", "CHRISTIAN", 2,
                lbl("Roman Catholic", "ரோமன் கத்தோலிக்கர்", "రోమన్ క్యాథలిక్", "റോമൻ കത്തോലിക്ക", "ರೋಮನ್ ಕ್ಯಾಥೋಲಿಕ್", "रोमन कैथोलिक"));
        addMd(MasterDataCategory.COMMUNITY, "JAT_SIKH", "SIKH", 1,
                lbl("Jat Sikh", "ஜாட் சீக்கியர்", "జాట్ సిక్కు", "ജാട്ട് സിഖ്", "ಜಾಟ್ ಸಿಖ್", "जाट सिख"));
        addMd(MasterDataCategory.COMMUNITY, "DIGAMBARA", "JAIN", 1,
                lbl("Digambara", "திகம்பரர்", "దిగంబర", "ദിഗംബര", "ದಿಗಂಬರ", "दिगंबर"));
        addMd(MasterDataCategory.COMMUNITY, "SHVETAMBARA", "JAIN", 2,
                lbl("Shvetambara", "ஸ்வேதாம்பரர்", "శ్వేతాంబర", "ശ്വേതാംബര", "ಶ್ವೇತಾಂಬರ", "श्वेतांबर"));

        // Mother tongues
        addMd(MasterDataCategory.MOTHER_TONGUE, "ta", null, 1,
                lbl("Tamil", "தமிழ்", "తమిళం", "തമിഴ്", "ತಮಿಳು", "तमिल"));
        addMd(MasterDataCategory.MOTHER_TONGUE, "te", null, 2,
                lbl("Telugu", "தெலுங்கு", "తెలుగు", "തെലുങ്ക്", "ತೆಲುಗು", "तेलुगु"));
        addMd(MasterDataCategory.MOTHER_TONGUE, "ml", null, 3,
                lbl("Malayalam", "மலையாளம்", "మలయాళం", "മലയാളം", "ಮಲಯಾಳಂ", "मलयालम"));
        addMd(MasterDataCategory.MOTHER_TONGUE, "kn", null, 4,
                lbl("Kannada", "கன்னடம்", "కన్నడ", "കന്നഡ", "ಕನ್ನಡ", "कन्नड़"));
        addMd(MasterDataCategory.MOTHER_TONGUE, "hi", null, 5,
                lbl("Hindi", "இந்தி", "హిందీ", "ഹിന്ദി", "ಹಿಂದಿ", "हिन्दी"));
        addMd(MasterDataCategory.MOTHER_TONGUE, "en", null, 6,
                lbl("English", "ஆங்கிலம்", "ఆంగ్లం", "ഇംഗ്ലീഷ്", "ಇಂಗ್ಲಿಷ್", "अंग्रेज़ी"));

        // Cities
        addMd(MasterDataCategory.CITY, "CHENNAI", null, 1,
                lbl("Chennai", "சென்னை", "చెన్నై", "ചെന്നൈ", "ಚೆನ್ನೈ", "चेन्नई"));
        addMd(MasterDataCategory.CITY, "BENGALURU", null, 2,
                lbl("Bengaluru", "பெங்களூரு", "బెంగళూరు", "ബംഗളൂരു", "ಬೆಂಗಳೂರು", "बेंगलुरु"));
        addMd(MasterDataCategory.CITY, "HYDERABAD", null, 3,
                lbl("Hyderabad", "ஹைதராபாத்", "హైదరాబాద్", "ഹൈദരാബാദ്", "ಹೈದರಾಬಾದ್", "हैदराबाद"));
        addMd(MasterDataCategory.CITY, "KOCHI", null, 4,
                lbl("Kochi", "கொச்சி", "కొచ్చి", "കൊച്ചി", "ಕೊಚ್ಚಿ", "कोच्चि"));
        addMd(MasterDataCategory.CITY, "MUMBAI", null, 5,
                lbl("Mumbai", "மும்பை", "ముంబై", "മുംബൈ", "ಮುಂಬೈ", "मुंबई"));
        addMd(MasterDataCategory.CITY, "NEW_DELHI", null, 6,
                lbl("New Delhi", "புது டெல்லி", "న్యూ ఢిల్లీ", "ന്യൂഡൽഹി", "ನವದೆಹಲಿ", "नई दिल्ली"));

        // Education
        addMd(MasterDataCategory.EDUCATION, "BTECH", null, 1,
                lbl("B.Tech / B.E.", "பி.டெக் / பி.இ.", "బి.టెక్ / బి.ఇ.", "ബി.ടെക് / ബി.ഇ.", "ಬಿ.ಟೆಕ್ / ಬಿ.ಇ.", "बी.टेक / बी.ई."));
        addMd(MasterDataCategory.EDUCATION, "MTECH", null, 2,
                lbl("M.Tech / M.S.", "எம்.டெக் / எம்.எஸ்.", "ఎం.టెక్ / ఎం.ఎస్.", "എം.ടെക് / എം.എസ്.", "ಎಂ.ಟೆಕ್ / ಎಂ.ಎಸ್.", "एम.टेक / एम.एस."));
        addMd(MasterDataCategory.EDUCATION, "MBA", null, 3,
                lbl("MBA", "எம்.பி.ஏ", "ఎం.బి.ఎ", "എം.ബി.എ", "ಎಂ.ಬಿ.ಎ", "एमबीए"));
        addMd(MasterDataCategory.EDUCATION, "MD", null, 4,
                lbl("MBBS / MD", "எம்.பி.பி.எஸ் / எம்.டி", "ఎంబిబిఎస్ / ఎండి", "എം.ബി.ബി.എസ് / എം.ഡി", "ಎಂಬಿಬಿಎಸ್ / ಎಂಡಿ", "एमबीबीएस / एमडी"));
        addMd(MasterDataCategory.EDUCATION, "CA", null, 5,
                lbl("Chartered Accountant (CA)", "பட்டயக் கணக்காளர் (CA)", "చార్టర్డ్ అకౌంటెంట్ (CA)", "ചാർട്ടേഡ് അക്കൗണ്ടന്റ് (CA)", "ಚಾರ್ಟರ್ಡ್ ಅಕೌಂಟೆಂಟ್ (CA)", "चार्टर्ड अकाउंटेंट (CA)"));

        // Rasis (subset + full 12)
        addMd(MasterDataCategory.RASI, "MESHA", null, 1, lbl("Mesha (Aries)", "மேஷம்", "మేషం", "മേടം", "ಮೇಷ", "मेष"));
        addMd(MasterDataCategory.RASI, "VRISHABHA", null, 2, lbl("Vrishabha (Taurus)", "ரிஷபம்", "వృషభం", "ഇടവം", "ವೃಷಭ", "वृषभ"));
        addMd(MasterDataCategory.RASI, "MITHUNA", null, 3, lbl("Mithuna (Gemini)", "மிதுனம்", "మిథునం", "മിഥുനം", "ಮಿಥುನ", "मिथुन"));
        addMd(MasterDataCategory.RASI, "KARKATAKA", null, 4, lbl("Karkataka (Cancer)", "கடகம்", "కర్కాటకం", "കർക്കിടകം", "ಕರ್ಕಾಟಕ", "कर्क"));
        addMd(MasterDataCategory.RASI, "SIMHA", null, 5, lbl("Simha (Leo)", "சிம்மம்", "సింహం", "ചിങ്ങം", "ಸಿಂಹ", "सिंह"));
        addMd(MasterDataCategory.RASI, "KANYA", null, 6, lbl("Kanya (Virgo)", "கன்னி", "కన్య", "കന്നി", "ಕನ್ಯಾ", "कन्या"));
        addMd(MasterDataCategory.RASI, "TULA", null, 7, lbl("Tula (Libra)", "துலாம்", "తుల", "തുലാം", "ತುಲಾ", "तुला"));
        addMd(MasterDataCategory.RASI, "VRISHCHIKA", null, 8, lbl("Vrishchika (Scorpio)", "விருச்சிகம்", "వృశ్చికం", "വൃശ്ചികം", "ವೃಶ್ಚಿಕ", "वृश्चिक"));
        addMd(MasterDataCategory.RASI, "DHANU", null, 9, lbl("Dhanu (Sagittarius)", "தனுசு", "ధనస్సు", "ധനു", "ಧನು", "धनु"));
        addMd(MasterDataCategory.RASI, "MAKARA", null, 10, lbl("Makara (Capricorn)", "மகரம்", "మకరం", "മകരം", "ಮಕರ", "मकर"));
        addMd(MasterDataCategory.RASI, "KUMBHA", null, 11, lbl("Kumbha (Aquarius)", "கும்பம்", "కుంభం", "കുംഭം", "ಕುಂಭ", "कुंभ"));
        addMd(MasterDataCategory.RASI, "MEENA", null, 12, lbl("Meena (Pisces)", "மீனம்", "మీనం", "മീനം", "ಮೀನ", "मीन"));

        // Nakshatras
        addMd(MasterDataCategory.NAKSHATRA, "ASHWINI", null, 1, lbl("Ashwini", "அஸ்வினி", "అశ్విని", "അശ്വതി", "ಅಶ್ವಿನಿ", "अश्विनी"));
        addMd(MasterDataCategory.NAKSHATRA, "BHARANI", null, 2, lbl("Bharani", "பரணி", "భరణి", "ഭരണി", "ಭರಣಿ", "भरणी"));
        addMd(MasterDataCategory.NAKSHATRA, "KRITTIKA", null, 3, lbl("Krittika", "கார்த்திகை", "కృత్తిక", "കാർത്തിക", "ಕೃತ್ತಿಕಾ", "कृत्तिका"));
        addMd(MasterDataCategory.NAKSHATRA, "ROHINI", null, 4, lbl("Rohini", "ரோகிணி", "రోహిణి", "രോഹിണി", "ರೋಹಿಣಿ", "रोहिणी"));
        addMd(MasterDataCategory.NAKSHATRA, "HASTA", null, 13, lbl("Hasta", "அஸ்தம்", "హస్త", "അത്തം", "ಹಸ್ತಾ", "हस्त"));
        addMd(MasterDataCategory.NAKSHATRA, "SWATI", null, 15, lbl("Swati", "சுவாதி", "స్వాతి", "ചോതി", "ಸ್ವಾತಿ", "स्वाति"));
        addMd(MasterDataCategory.NAKSHATRA, "MULA", null, 19, lbl("Mula", "மூலம்", "మూల", "മൂലം", "ಮೂಲಾ", "मूल"));
        addMd(MasterDataCategory.NAKSHATRA, "REVATI", null, 27, lbl("Revati", "ரேவதி", "రేవతి", "രേവതി", "ರೇವತಿ", "रेवती"));
    }

    private void addMd(MasterDataCategory cat, String key, String parentKey, int order, Map<String, String> labels) {
        MasterDataItem item = new MasterDataItem(null, cat, key, parentKey, labels, order, true);
        masterDataStore.save(item);
    }

    private Map<String, String> lbl(String en, String ta, String te, String ml, String kn, String hi) {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("en", en);
        m.put("ta", ta);
        m.put("te", te);
        m.put("ml", ml);
        m.put("kn", kn);
        m.put("hi", hi);
        return m;
    }
}
