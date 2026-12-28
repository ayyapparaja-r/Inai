package com.inai.matrimony;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles({"dev", "mock"})
class MatrimonyEndToEndIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void fullMatrimonySecurityPrivacyAndAdminFlow() throws Exception {
        // 1. 6-Language Accept-Language localization check
        for (String lang : List.of("en", "ta", "te", "ml", "kn", "hi")) {
            mockMvc.perform(get("/api/v1/master-data")
                            .param("category", "RELIGION")
                            .header("Accept-Language", lang))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(true))
                    .andExpect(jsonPath("$.data.items[0].label").isNotEmpty());
        }

        // 2. Register User A & User B with Dev OTPs
        String aEmail = "e2e.arun@example.com";
        String aPhone = "9840990001";
        MvcResult regARes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", aEmail,
                                "mobileNumber", aPhone,
                                "countryCode", "+91",
                                "password", "User@12345",
                                "preferredLanguage", "ta"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.mobileVerified").value(false))
                .andExpect(jsonPath("$.data.emailVerified").value(false))
                .andExpect(jsonPath("$.data.devMobileOtp").isNotEmpty())
                .andExpect(jsonPath("$.data.devEmailOtp").isNotEmpty())
                .andReturn();

        JsonNode aData = objectMapper.readTree(regARes.getResponse().getContentAsString()).get("data");
        String aToken = aData.get("accessToken").asText();
        String aMobileOtp = aData.get("devMobileOtp").asText();
        String aEmailOtp = aData.get("devEmailOtp").asText();

        String bEmail = "e2e.meera@example.com";
        String bPhone = "9840990002";
        MvcResult regBRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", bEmail,
                                "mobileNumber", bPhone,
                                "countryCode", "+91",
                                "password", "User@12345",
                                "preferredLanguage", "en"
                        ))))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode bData = objectMapper.readTree(regBRes.getResponse().getContentAsString()).get("data");
        String bToken = bData.get("accessToken").asText();
        String bCode = bData.get("profileCode").asText();
        String bMobileOtp = bData.get("devMobileOtp").asText();
        String bEmailOtp = bData.get("devEmailOtp").asText();

        // 3. Strict Dual Verification Gate: 403 VERIFICATION_REQUIRED before & after half verification
        mockMvc.perform(get("/api/v1/matches").header("Authorization", "Bearer " + aToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("VERIFICATION_REQUIRED"));

        mockMvc.perform(post("/api/v1/verification/verify-otp")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "SMS", "otp", aMobileOtp))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.mobileVerified").value(true))
                .andExpect(jsonPath("$.data.canAccessProfiles").value(false));

        // Still 403 with only mobile verified!
        mockMvc.perform(get("/api/v1/profiles/me").header("Authorization", "Bearer " + aToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("VERIFICATION_REQUIRED"));

        // Verify email -> unlocked!
        mockMvc.perform(post("/api/v1/verification/verify-otp")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL", "otp", aEmailOtp))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.canAccessProfiles").value(true));

        // Dual verify User B
        mockMvc.perform(post("/api/v1/verification/verify-otp")
                        .header("Authorization", "Bearer " + bToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "MOBILE", "otp", bMobileOtp))))
                .andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/verification/verify-otp")
                        .header("Authorization", "Bearer " + bToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL", "otp", bEmailOtp))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.canAccessProfiles").value(true));

        // 4. Legal minimum age validation (21M / 18F) & Profile Update
        mockMvc.perform(put("/api/v1/profiles/me")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "fullName", "Too Young",
                                "gender", "MALE",
                                "dateOfBirth", "2008-01-01"
                        ))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("INVALID_AGE"));

        mockMvc.perform(put("/api/v1/profiles/me")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "fullName", "Arun Krishnan",
                                "gender", "MALE",
                                "dateOfBirth", "1995-05-12",
                                "heightCm", 176,
                                "religion", "HINDU",
                                "community", "Iyer",
                                "motherTongue", "ta",
                                "city", "Chennai",
                                "religionDetails", Map.of("rasi", "VRISHABHA", "nakshatra", "ROHINI", "dosham", "NO")
                        ))))
                .andExpect(status().isOk());

        mockMvc.perform(put("/api/v1/profiles/me")
                        .header("Authorization", "Bearer " + bToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "fullName", "Meera Subramanian",
                                "gender", "FEMALE",
                                "dateOfBirth", "1997-07-20",
                                "heightCm", 164,
                                "religion", "HINDU",
                                "community", "Iyer",
                                "motherTongue", "ta",
                                "city", "Bengaluru",
                                "religionDetails", Map.of("rasi", "KARKATAKA", "nakshatra", "PUSHYA", "dosham", "NO")
                        ))))
                .andExpect(status().isOk());

        // 5. Compatibility (10 Poruthams + 36-pt Ashtakoota)
        mockMvc.perform(post("/api/v1/compatibility/porutham")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("targetProfileCode", bCode))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.mode").value("HINDU_HOROSCOPE"))
                .andExpect(jsonPath("$.data.poruthamTotal").value(10))
                .andExpect(jsonPath("$.data.ashtakootaMax").value(36.0));

        // 6. ZERO-LEAK Contact Privacy Lifecycle (Masked -> Pending -> Approved -> Revoked)
        MvcResult beforeRes = mockMvc.perform(get("/api/v1/profiles/" + bCode)
                        .header("Authorization", "Bearer " + aToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.contactVisible").value(false))
                .andExpect(jsonPath("$.data.contactRequestStatus").value("NONE"))
                .andReturn();
        String rawBefore = beforeRes.getResponse().getContentAsString();
        assertThat(rawBefore).doesNotContain(bPhone).doesNotContain(bEmail);

        MvcResult reqRes = mockMvc.perform(post("/api/v1/contact-requests/" + bCode)
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("note", "Family would like to speak"))))
                .andExpect(status().isOk())
                .andReturn();
        String reqId = objectMapper.readTree(reqRes.getResponse().getContentAsString()).get("data").get("id").asText();

        // Requester cannot self-approve -> 403!
        mockMvc.perform(patch("/api/v1/contact-requests/" + reqId)
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("action", "APPROVE"))))
                .andExpect(status().isForbidden());

        // Owner approves -> real phone & email revealed!
        mockMvc.perform(patch("/api/v1/contact-requests/" + reqId)
                        .header("Authorization", "Bearer " + bToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("action", "APPROVE"))))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/profiles/" + bCode)
                        .header("Authorization", "Bearer " + aToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.contactVisible").value(true))
                .andExpect(jsonPath("$.data.phoneNumber").value(bPhone))
                .andExpect(jsonPath("$.data.email").value(bEmail));

        // Owner revokes -> immediately re-masked with zero leak!
        mockMvc.perform(patch("/api/v1/contact-requests/" + reqId)
                        .header("Authorization", "Bearer " + bToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("action", "REVOKE"))))
                .andExpect(status().isOk());

        MvcResult revokedRes = mockMvc.perform(get("/api/v1/profiles/" + bCode)
                        .header("Authorization", "Bearer " + aToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.contactVisible").value(false))
                .andExpect(jsonPath("$.data.contactRequestStatus").value("REVOKED"))
                .andReturn();
        String rawRevoked = revokedRes.getResponse().getContentAsString();
        assertThat(rawRevoked).doesNotContain(bPhone).doesNotContain(bEmail);

        // 7. In-App Chat works independently while contacts remain masked
        MvcResult convRes = mockMvc.perform(post("/api/v1/chat/conversations/" + bCode)
                        .header("Authorization", "Bearer " + aToken))
                .andExpect(status().isOk())
                .andReturn();
        String convId = objectMapper.readTree(convRes.getResponse().getContentAsString()).get("data").get("id").asText();

        mockMvc.perform(post("/api/v1/chat/conversations/" + convId + "/messages")
                        .header("Authorization", "Bearer " + aToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("content", "Vanakkam! Safe in-app message"))))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/chat/conversations/" + convId + "/messages")
                        .header("Authorization", "Bearer " + bToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].content").value("Vanakkam! Safe in-app message"));

        // 8. Admin RBAC Isolation (ROLE_USER -> 403), Admin Login, Master Data + Audit Logs
        mockMvc.perform(get("/api/v1/admin/dashboard/metrics")
                        .header("Authorization", "Bearer " + aToken))
                .andExpect(status().isForbidden());

        MvcResult adminLogin = mockMvc.perform(post("/api/v1/admin/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "admin@inaimatrimony.com",
                                "password", "Admin@12345"
                        ))))
                .andExpect(status().isOk())
                .andReturn();
        String adminToken = objectMapper.readTree(adminLogin.getResponse().getContentAsString())
                .get("data").get("accessToken").asText();

        mockMvc.perform(get("/api/v1/admin/dashboard/metrics")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalUsers").isNumber());

        MvcResult mdRes = mockMvc.perform(post("/api/v1/admin/master-data")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "category", "SUPPORTED_LANGUAGE",
                                "key", "mr",
                                "labels", Map.of("en", "Marathi", "hi", "मराठी", "mr", "मराठी"),
                                "sortOrder", 7,
                                "active", true
                        ))))
                .andExpect(status().isOk())
                .andReturn();
        String mdId = objectMapper.readTree(mdRes.getResponse().getContentAsString()).get("data").get("id").asText();

        mockMvc.perform(delete("/api/v1/admin/master-data/" + mdId)
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());

        mockMvc.perform(get("/api/v1/admin/audit-logs")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].action").isNotEmpty());
    }

    @Test
    void otpBruteForceAndRateLimitProtection() throws Exception {
        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "otp.ratelimit@example.com",
                                "mobileNumber", "9840990099",
                                "countryCode", "+91",
                                "password", "User@12345",
                                "preferredLanguage", "en"
                        ))))
                .andExpect(status().isOk())
                .andReturn();
        String token = objectMapper.readTree(regRes.getResponse().getContentAsString())
                .get("data").get("accessToken").asText();

        // 5 wrong attempts invalidate OTP
        for (int i = 0; i < 4; i++) {
            mockMvc.perform(post("/api/v1/verification/verify-otp")
                            .header("Authorization", "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL", "otp", "000000"))))
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("OTP_INVALID"));
        }
        mockMvc.perform(post("/api/v1/verification/verify-otp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL", "otp", "000000"))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("OTP_INVALIDATED"));

        // Register sent 1 EMAIL OTP; 2 more succeed, 4th within 15 min -> 429 TOO_MANY_REQUESTS
        mockMvc.perform(post("/api/v1/verification/send-otp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL"))))
                .andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/verification/send-otp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL"))))
                .andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/verification/send-otp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL"))))
                .andExpect(status().isTooManyRequests())
                .andExpect(jsonPath("$.code").value("OTP_RATE_LIMITED"));
    }
}
