package com.inai.matrimony.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.util.Arrays;
import java.util.List;

@ConfigurationProperties(prefix = "app")
public class AppProperties {
    private Jwt jwt = new Jwt();
    private Verification verification = new Verification();
    private Twilio twilio = new Twilio();
    private Cors cors = new Cors();
    private AdminBootstrap adminBootstrap = new AdminBootstrap();

    public Jwt getJwt() { return jwt; }
    public void setJwt(Jwt jwt) { this.jwt = jwt; }

    public Verification getVerification() { return verification; }
    public void setVerification(Verification verification) { this.verification = verification; }

    public Twilio getTwilio() { return twilio; }
    public void setTwilio(Twilio twilio) { this.twilio = twilio; }

    public Cors getCors() { return cors; }
    public void setCors(Cors cors) { this.cors = cors; }

    public AdminBootstrap getAdminBootstrap() { return adminBootstrap; }
    public void setAdminBootstrap(AdminBootstrap adminBootstrap) { this.adminBootstrap = adminBootstrap; }

    public static class Jwt {
        private String secret;
        private long accessExpiryMs = 900_000L;
        private long refreshExpiryMs = 604_800_000L;

        public String getSecret() { return secret; }
        public void setSecret(String secret) { this.secret = secret; }

        public long getAccessExpiryMs() { return accessExpiryMs; }
        public void setAccessExpiryMs(long accessExpiryMs) { this.accessExpiryMs = accessExpiryMs; }

        public long getRefreshExpiryMs() { return refreshExpiryMs; }
        public void setRefreshExpiryMs(long refreshExpiryMs) { this.refreshExpiryMs = refreshExpiryMs; }
    }

    public static class Verification {
        private boolean twilioEnabled = false;
        private boolean exposeDevOtp = false;
        private int otpExpiryMinutes = 5;
        private int maxSendsPerWindow = 3;
        private int sendWindowMinutes = 15;
        private int maxAttempts = 5;

        public boolean isTwilioEnabled() { return twilioEnabled; }
        public void setTwilioEnabled(boolean twilioEnabled) { this.twilioEnabled = twilioEnabled; }

        public boolean isExposeDevOtp() { return exposeDevOtp; }
        public void setExposeDevOtp(boolean exposeDevOtp) { this.exposeDevOtp = exposeDevOtp; }

        public int getOtpExpiryMinutes() { return otpExpiryMinutes; }
        public void setOtpExpiryMinutes(int otpExpiryMinutes) { this.otpExpiryMinutes = otpExpiryMinutes; }

        public int getMaxSendsPerWindow() { return maxSendsPerWindow; }
        public void setMaxSendsPerWindow(int maxSendsPerWindow) { this.maxSendsPerWindow = maxSendsPerWindow; }

        public int getSendWindowMinutes() { return sendWindowMinutes; }
        public void setSendWindowMinutes(int sendWindowMinutes) { this.sendWindowMinutes = sendWindowMinutes; }

        public int getMaxAttempts() { return maxAttempts; }
        public void setMaxAttempts(int maxAttempts) { this.maxAttempts = maxAttempts; }
    }

    public static class Twilio {
        private String accountSid = "";
        private String authToken = "";
        private String verifyServiceSid = "";
        private String fromPhone = "";
        private String sendgridApiKey = "";
        private String fromEmail = "noreply@inaimatrimony.com";

        public String getAccountSid() { return accountSid; }
        public void setAccountSid(String accountSid) { this.accountSid = accountSid; }

        public String getAuthToken() { return authToken; }
        public void setAuthToken(String authToken) { this.authToken = authToken; }

        public String getVerifyServiceSid() { return verifyServiceSid; }
        public void setVerifyServiceSid(String verifyServiceSid) { this.verifyServiceSid = verifyServiceSid; }

        public String getFromPhone() { return fromPhone; }
        public void setFromPhone(String fromPhone) { this.fromPhone = fromPhone; }

        public String getSendgridApiKey() { return sendgridApiKey; }
        public void setSendgridApiKey(String sendgridApiKey) { this.sendgridApiKey = sendgridApiKey; }

        public String getFromEmail() { return fromEmail; }
        public void setFromEmail(String fromEmail) { this.fromEmail = fromEmail; }
    }

    public static class Cors {
        private String allowedOrigins = "http://localhost:3000,http://localhost:8091,http://localhost:8092";

        public String getAllowedOrigins() { return allowedOrigins; }
        public void setAllowedOrigins(String allowedOrigins) { this.allowedOrigins = allowedOrigins; }

        public List<String> getAllowedOriginsList() {
            if (allowedOrigins == null || allowedOrigins.isBlank()) {
                return List.of("http://localhost:3000", "http://localhost:8091", "http://localhost:8092");
            }
            return Arrays.stream(allowedOrigins.split(","))
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .toList();
        }
    }

    public static class AdminBootstrap {
        private String email = "admin@inaimatrimony.com";
        private String password = "Admin@12345";

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }

        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
    }
}
