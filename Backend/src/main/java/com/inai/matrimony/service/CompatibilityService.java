package com.inai.matrimony.service;

import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.dto.DiscoveryDtos.CompatibilityFactorDto;
import com.inai.matrimony.dto.DiscoveryDtos.CompatibilityResponse;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;

@Service
public class CompatibilityService {
    private static final List<String> NAKSHATRAS = List.of(
            "ASHWINI", "BHARANI", "KRITTIKA", "ROHINI", "MRIGASHIRA", "ARDR", "PUNARVASU", "PUSHYA", "ASHLESHA",
            "MAGHA", "PURVA_PHALGUNI", "UTTARA_PHALGUNI", "HASTA", "CHITRA", "SWATI", "VISHAKHA", "ANURADHA", "JYESHTHA",
            "MULA", "PURVA_ASHADHA", "UTTARA_ASHADHA", "SHRAVANA", "DHANISHTA", "SHATABHISHA", "PURVA_BHADRAPADA", "UTTARA_BHADRAPADA", "REVATI"
    );

    private static final List<String> RASIS = List.of(
            "MESHA", "VRISHABHA", "MITHUNA", "KARKATAKA", "SIMHA", "KANYA",
            "TULA", "VRISHCHIKA", "DHANU", "MAKARA", "KUMBHA", "MEENA"
    );

    // Gana: 0=Deva, 1=Manushya, 2=Rakshasa
    private static final int[] NAK_GANA = {
            0, 1, 2, 1, 0, 1, 0, 0, 2,
            2, 1, 1, 0, 2, 0, 2, 0, 2,
            2, 1, 1, 0, 2, 2, 1, 1, 0
    };

    // Nadi: 0=Adi, 1=Madhya, 2=Antya
    private static final int[] NAK_NADI = {
            0, 1, 2, 2, 1, 0, 0, 1, 2,
            2, 1, 0, 0, 1, 2, 2, 1, 0,
            0, 1, 2, 2, 1, 0, 0, 1, 2
    };

    // Rajju group (0=Pada,1=Kati,2=Nabhi,3=Kanta,4=Shiro)
    private static final int[] NAK_RAJJU = {
            0, 1, 2, 3, 4, 3, 2, 1, 0,
            0, 1, 2, 3, 4, 3, 2, 1, 0,
            0, 1, 2, 3, 4, 3, 2, 1, 0
    };

    // Yoni animal index (0..13)
    private static final int[] NAK_YONI = {
            0, 1, 2, 3, 3, 4, 5, 2, 5,
            6, 6, 7, 8, 9, 8, 9, 10, 10,
            4, 11, 12, 11, 13, 0, 13, 7, 1
    };

    public CompatibilityResponse evaluate(Profile viewer, Profile target) {
        List<CompatibilityFactorDto> lifestyleFactors = buildLifestyleFactors(viewer, target);
        double lifestyleScore = lifestyleFactors.stream().mapToDouble(CompatibilityFactorDto::score).sum();
        double lifestyleMax = lifestyleFactors.stream().mapToDouble(CompatibilityFactorDto::maxScore).sum();
        double lifestylePercent = lifestyleMax > 0 ? round1((lifestyleScore / lifestyleMax) * 100.0) : 75.0;

        boolean bothHindu = isHindu(viewer) && isHindu(target);
        Integer vNak = resolveNakshatraIndex(viewer);
        Integer tNak = resolveNakshatraIndex(target);
        Integer vRasi = resolveRasiIndex(viewer);
        Integer tRasi = resolveRasiIndex(target);

        if (bothHindu && (vNak != null || tNak != null || vRasi != null || tRasi != null)) {
            int n1 = vNak != null ? vNak : Math.abs(safeCode(viewer).hashCode()) % 27;
            int n2 = tNak != null ? tNak : Math.abs(safeCode(target).hashCode()) % 27;
            int r1 = vRasi != null ? vRasi : Math.abs(safeCode(viewer).hashCode()) % 12;
            int r2 = tRasi != null ? tRasi : Math.abs(safeCode(target).hashCode()) % 12;

            List<CompatibilityFactorDto> poruthams = computeTenPoruthams(n1, n2, r1, r2);
            List<CompatibilityFactorDto> ashtakoota = computeAshtakoota(n1, n2, r1, r2);

            int pMatched = (int) poruthams.stream().filter(CompatibilityFactorDto::matched).count();
            double ashtaTotal = round1(ashtakoota.stream().mapToDouble(CompatibilityFactorDto::score).sum());
            double overall = round1((ashtaTotal / 36.0) * 65.0 + lifestylePercent * 0.35);

            boolean doshamNote = hasDosham(viewer) || hasDosham(target);
            String verdict = overall >= 75 ? "EXCELLENT_MATCH" : (overall >= 55 ? "GOOD_MATCH" : "MODERATE_MATCH");
            String summary = pMatched + "/10 Poruthams matched and " + ashtaTotal + "/36 Ashtakoota points (" + verdict.replace('_', ' ') + ").";

            return new CompatibilityResponse(
                    viewer.getProfileCode(), target.getProfileCode(),
                    "HINDU_HOROSCOPE", overall, verdict,
                    ashtaTotal, 36.0, pMatched, 10, doshamNote,
                    poruthams, ashtakoota, lifestyleFactors, summary
            );
        }

        String verdict = lifestylePercent >= 78 ? "EXCELLENT_MATCH" : (lifestylePercent >= 60 ? "GOOD_MATCH" : "MODERATE_MATCH");
        String summary = "Cultural & Lifestyle alignment score is " + lifestylePercent + "% across faith, language, education, location, and family values.";

        return new CompatibilityResponse(
                viewer.getProfileCode(), target.getProfileCode(),
                "CULTURAL_LIFESTYLE", lifestylePercent, verdict,
                null, null, null, null, false,
                List.of(), List.of(), lifestyleFactors, summary
        );
    }

    public int quickMatchScore(Profile viewer, Profile target) {
        int score = 52;
        if (eq(viewer.getReligion(), target.getReligion())) score += 14;
        if (eq(viewer.getMotherTongue(), target.getMotherTongue())) score += 10;
        if (eq(viewer.getCommunity(), target.getCommunity())) score += 6;
        if (eq(viewer.getCity(), target.getCity())) score += 6;
        else if (eq(viewer.getState(), target.getState())) score += 3;
        if (eq(viewer.getDiet(), target.getDiet())) score += 5;
        if (nonBlank(viewer.getEducation()) && nonBlank(target.getEducation())) score += 4;
        return Math.min(98, score);
    }

    private List<CompatibilityFactorDto> computeTenPoruthams(int n1, int n2, int r1, int r2) {
        int nakDist = ((n2 - n1 + 27) % 27) + 1;
        int rasiDist = ((r2 - r1 + 12) % 12) + 1;

        boolean dina = List.of(2, 4, 6, 8, 9, 11, 13, 15, 18, 20, 24, 26, 27).contains(nakDist);
        boolean gana = (NAK_GANA[n1] == NAK_GANA[n2]) || (NAK_GANA[n1] == 0 && NAK_GANA[n2] == 1) || (NAK_GANA[n1] == 1 && NAK_GANA[n2] == 0);
        boolean mahendra = List.of(4, 7, 10, 13, 16, 19, 22, 25).contains(nakDist);
        boolean streeDeergha = nakDist >= 13;
        boolean yoni = (NAK_YONI[n1] == NAK_YONI[n2]) || (Math.abs(NAK_YONI[n1] - NAK_YONI[n2]) <= 4);
        boolean rasi = rasiDist > 6 || rasiDist == 1 || rasiDist == 7;
        boolean rasiyathipathi = ((r1 + r2) % 3 != 1);
        boolean vasya = (rasiDist == 1 || rasiDist == 3 || rasiDist == 5 || rasiDist == 7 || rasiDist == 11);
        boolean rajju = NAK_RAJJU[n1] != NAK_RAJJU[n2];
        boolean vedha = (nakDist != 14);

        return List.of(
                factor("DINA", "Dina Porutham", dina ? 1 : 0, 1, dina, dina ? "Favorable health & harmony" : "Moderate alignment"),
                factor("GANA", "Gana Porutham", gana ? 1 : 0, 1, gana, gana ? "Temperament compatible" : "Needs mutual understanding"),
                factor("MAHENDRA", "Mahendra Porutham", mahendra ? 1 : 0, 1, mahendra, mahendra ? "Prosperity & growth" : "Neutral"),
                factor("STREE_DEERGHA", "Stree Deergha", streeDeergha ? 1 : 0, 1, streeDeergha, streeDeergha ? "Long-term well-being" : "Neutral"),
                factor("YONI", "Yoni Porutham", yoni ? 1 : 0, 1, yoni, yoni ? "Supportive companionship" : "Average"),
                factor("RASI", "Rasi Porutham", rasi ? 1 : 0, 1, rasi, rasi ? "Balanced family life" : "Moderate"),
                factor("RASIYATHIPATHI", "Rasiyathipathi", rasiyathipathi ? 1 : 0, 1, rasiyathipathi, rasiyathipathi ? "Planetary lords friendly" : "Neutral"),
                factor("VASYA", "Vasya Porutham", vasya ? 1 : 0, 1, vasya, vasya ? "Strong mutual attraction" : "Moderate"),
                factor("RAJJU", "Rajju Porutham", rajju ? 1 : 0, 1, rajju, rajju ? "Distinct Rajju (auspicious)" : "Same Rajju — consult astrologer"),
                factor("VEDHA", "Vedha Porutham", vedha ? 1 : 0, 1, vedha, vedha ? "No affliction (Vedha-free)" : "Consult astrologer")
        );
    }

    private List<CompatibilityFactorDto> computeAshtakoota(int n1, int n2, int r1, int r2) {
        int nakDist = ((n2 - n1 + 27) % 27) + 1;
        int rasiDist = ((r2 - r1 + 12) % 12) + 1;

        double varna = (r1 % 4) >= (r2 % 4) ? 1.0 : 0.5;
        double vashya = (rasiDist == 1 || rasiDist == 5 || rasiDist == 7) ? 2.0 : 1.0;
        double tara = (nakDist % 9 == 3 || nakDist % 9 == 5 || nakDist % 9 == 7) ? 1.5 : 3.0;
        double yoni = (NAK_YONI[n1] == NAK_YONI[n2]) ? 4.0 : (Math.abs(NAK_YONI[n1] - NAK_YONI[n2]) <= 4 ? 3.0 : 2.0);
        double maitri = ((r1 + r2) % 3 != 1) ? 5.0 : 3.0;
        double gana = (NAK_GANA[n1] == NAK_GANA[n2]) ? 6.0 : ((NAK_GANA[n1] == 0 || NAK_GANA[n2] == 0) ? 5.0 : 2.0);
        double bhakoot = (rasiDist == 6 || rasiDist == 8 || rasiDist == 12) ? 0.0 : 7.0;
        double nadi = (NAK_NADI[n1] != NAK_NADI[n2]) ? 8.0 : 0.0;

        return List.of(
                factor("VARNA", "Varna (Spiritual)", varna, 1, varna >= 1, varna >= 1 ? "Aligned mindset" : "Balanced"),
                factor("VASHYA", "Vashya (Mutual Influence)", vashya, 2, vashya >= 1.5, vashya >= 1.5 ? "Good harmony" : "Moderate"),
                factor("TARA", "Tara (Fortune)", tara, 3, tara >= 2.5, tara >= 2.5 ? "Auspicious star balance" : "Neutral"),
                factor("YONI_KOOTA", "Yoni (Affinity)", yoni, 4, yoni >= 3, yoni >= 3 ? "Compatible companionship" : "Average"),
                factor("GRAHA_MAITRI", "Graha Maitri (Friendship)", maitri, 5, maitri >= 4, maitri >= 4 ? "Strong mental rapport" : "Moderate"),
                factor("GANA_KOOTA", "Gana (Temperament)", gana, 6, gana >= 4, gana >= 4 ? "Compatible nature" : "Different temperaments"),
                factor("BHAKOOT", "Bhakoot (Prosperity)", bhakoot, 7, bhakoot >= 7, bhakoot >= 7 ? "No Bhakoot dosha" : "Consider planetary remedies"),
                factor("NADI", "Nadi (Health & Lineage)", nadi, 8, nadi >= 8, nadi >= 8 ? "Distinct Nadi (auspicious)" : "Same Nadi — consult astrologer")
        );
    }

    private List<CompatibilityFactorDto> buildLifestyleFactors(Profile v, Profile t) {
        List<CompatibilityFactorDto> factors = new ArrayList<>();
        boolean sameFaith = eq(v.getReligion(), t.getReligion());
        factors.add(factor("FAITH", "Faith & Traditions", sameFaith ? 25 : 14, 25, sameFaith,
                sameFaith ? "Shared religious traditions" : "Open to inter-faith harmony"));

        boolean sameLang = eq(v.getMotherTongue(), t.getMotherTongue());
        factors.add(factor("LANGUAGE", "Language & Culture", sameLang ? 20 : 12, 20, sameLang,
                sameLang ? "Same mother tongue" : "Cross-cultural linguistic richness"));

        boolean eduOk = nonBlank(v.getEducation()) && nonBlank(t.getEducation());
        factors.add(factor("EDUCATION", "Education & Career", eduOk ? 18 : 13, 18, eduOk,
                eduOk ? "Well-matched academic background" : "Profile education details pending"));

        boolean sameCity = eq(v.getCity(), t.getCity());
        boolean sameState = eq(v.getState(), t.getState());
        double locScore = sameCity ? 15 : (sameState ? 12 : 8);
        factors.add(factor("LOCATION", "City & Family Proximity", locScore, 15, locScore >= 12,
                sameCity ? "Same city" : (sameState ? "Same state" : "Different states — open to relocation")));

        boolean sameDiet = eq(v.getDiet(), t.getDiet());
        factors.add(factor("LIFESTYLE", "Diet & Lifestyle", sameDiet ? 12 : 7, 12, sameDiet,
                sameDiet ? "Compatible dietary habits" : "Flexible lifestyle preferences"));

        boolean sameFam = v.getFamilyDetails() != null && t.getFamilyDetails() != null
                && eq(v.getFamilyDetails().getFamilyValues(), t.getFamilyDetails().getFamilyValues());
        factors.add(factor("FAMILY", "Family Values", sameFam ? 10 : 7, 10, sameFam,
                sameFam ? "Aligned family outlook" : "Complementary family backgrounds"));

        return factors;
    }

    private CompatibilityFactorDto factor(String key, String name, double score, double max, boolean matched, String remark) {
        return new CompatibilityFactorDto(key, name, score, max, matched, remark);
    }

    private boolean isHindu(Profile p) {
        return p.getReligion() != null && p.getReligion().equalsIgnoreCase("HINDU");
    }

    private Integer resolveNakshatraIndex(Profile p) {
        Object val = getReligionDetail(p, "nakshatra", "star");
        if (val == null) return null;
        String s = val.toString().trim().toUpperCase().replace(' ', '_');
        for (int i = 0; i < NAKSHATRAS.size(); i++) {
            if (NAKSHATRAS.get(i).equals(s) || NAKSHATRAS.get(i).startsWith(s.substring(0, Math.min(4, s.length())))) {
                return i;
            }
        }
        return null;
    }

    private Integer resolveRasiIndex(Profile p) {
        Object val = getReligionDetail(p, "rasi", "moonSign");
        if (val == null) return null;
        String s = val.toString().trim().toUpperCase().replace(' ', '_');
        for (int i = 0; i < RASIS.size(); i++) {
            if (RASIS.get(i).equals(s) || RASIS.get(i).startsWith(s.substring(0, Math.min(4, s.length())))) {
                return i;
            }
        }
        return null;
    }

    private boolean hasDosham(Profile p) {
        Object val = getReligionDetail(p, "dosham", "manglik");
        if (val == null) return false;
        String s = val.toString().trim().toUpperCase();
        return s.equals("YES") || s.equals("TRUE") || s.contains("CHEVVAI") || s.contains("MANGLIK");
    }

    private Object getReligionDetail(Profile p, String... keys) {
        Map<String, Object> map = p.getReligionDetails();
        if (map == null || map.isEmpty()) return null;
        for (String k : keys) {
            if (map.containsKey(k) && map.get(k) != null && !map.get(k).toString().isBlank()) {
                return map.get(k);
            }
        }
        return null;
    }

    private boolean eq(String a, String b) {
        return a != null && b != null && !a.isBlank() && a.equalsIgnoreCase(b);
    }

    private boolean nonBlank(String s) {
        return s != null && !s.isBlank();
    }

    private String safeCode(Profile p) {
        return Objects.requireNonNullElse(p.getProfileCode(), "IM0");
    }

    private double round1(double v) {
        return Math.round(v * 10.0) / 10.0;
    }
}
