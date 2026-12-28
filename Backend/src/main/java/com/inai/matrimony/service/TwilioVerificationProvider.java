package com.inai.matrimony.service;

import com.inai.matrimony.config.AppProperties;
import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.twilio.Twilio;
import com.twilio.rest.api.v2010.account.Message;
import com.twilio.type.PhoneNumber;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

@Service
@ConditionalOnProperty(name = "app.verification.twilio-enabled", havingValue = "true")
public class TwilioVerificationProvider implements VerificationProvider {
    private static final Logger log = LoggerFactory.getLogger(TwilioVerificationProvider.class);
    private final AppProperties properties;
    private final HttpClient httpClient = HttpClient.newHttpClient();

    public TwilioVerificationProvider(AppProperties properties) {
        this.properties = properties;
        AppProperties.Twilio tw = properties.getTwilio();
        if (tw.getAccountSid() != null && !tw.getAccountSid().isBlank()
                && tw.getAuthToken() != null && !tw.getAuthToken().isBlank()) {
            Twilio.init(tw.getAccountSid(), tw.getAuthToken());
        }
    }

    @Override
    public void sendOtp(OtpChannel channel, String destination, String otpCode) {
        AppProperties.Twilio tw = properties.getTwilio();
        if (channel == OtpChannel.MOBILE) {
            if (tw.getFromPhone() == null || tw.getFromPhone().isBlank()) {
                log.warn("Twilio fromPhone not configured; skipping live SMS send.");
                return;
            }
            Message.creator(
                    new PhoneNumber(destination),
                    new PhoneNumber(tw.getFromPhone()),
                    "Your Inai Matrimony verification code is " + otpCode + ". Valid for 5 minutes."
            ).create();
        } else {
            if (tw.getSendgridApiKey() == null || tw.getSendgridApiKey().isBlank()) {
                log.warn("SendGrid API key not configured; skipping live email send.");
                return;
            }
            try {
                String json = """
                        {
                          "personalizations": [{"to": [{"email": "%s"}]}],
                          "from": {"email": "%s"},
                          "subject": "Inai Matrimony Email Verification Code",
                          "content": [{"type": "text/plain", "value": "Your verification OTP is %s. Valid for 5 minutes."}]
                        }
                        """.formatted(escapeJson(destination), escapeJson(tw.getFromEmail()), escapeJson(otpCode));
                HttpRequest req = HttpRequest.newBuilder()
                        .uri(URI.create("https://api.sendgrid.com/v3/mail/send"))
                        .header("Authorization", "Bearer " + tw.getSendgridApiKey())
                        .header("Content-Type", "application/json")
                        .POST(HttpRequest.BodyPublishers.ofString(json))
                        .build();
                HttpResponse<String> resp = httpClient.send(req, HttpResponse.BodyHandlers.ofString());
                if (resp.statusCode() >= 400) {
                    log.error("SendGrid returned HTTP {}", resp.statusCode());
                }
            } catch (Exception ex) {
                log.error("Failed to send OTP email via SendGrid", ex);
            }
        }
    }

    @Override
    public String providerName() {
        return "TWILIO";
    }

    private String escapeJson(String input) {
        if (input == null) return "";
        return input.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
