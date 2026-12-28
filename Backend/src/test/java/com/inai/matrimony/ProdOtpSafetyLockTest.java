package com.inai.matrimony;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = {
        "app.verification.expose-dev-otp=true",
        "app.verification.twilio-enabled=false"
})
@AutoConfigureMockMvc
@ActiveProfiles({"prod", "mock"})
class ProdOtpSafetyLockTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void prodProfileNeverExposesDevOtpEvenWhenMisconfigured() throws Exception {
        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "prod.lock@example.com",
                                "mobileNumber", "9840888777",
                                "countryCode", "+91",
                                "password", "User@12345",
                                "preferredLanguage", "en"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.devMobileOtp").doesNotExist())
                .andExpect(jsonPath("$.data.devEmailOtp").doesNotExist())
                .andReturn();

        String rawReg = regRes.getResponse().getContentAsString();
        assertThat(rawReg).doesNotContain("devMobileOtp").doesNotContain("devEmailOtp");

        String token = objectMapper.readTree(rawReg).get("data").get("accessToken").asText();
        MvcResult otpRes = mockMvc.perform(post("/api/v1/verification/send-otp")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("channel", "EMAIL"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.devOtp").doesNotExist())
                .andReturn();

        assertThat(otpRes.getResponse().getContentAsString()).doesNotContain("devOtp");
    }
}
