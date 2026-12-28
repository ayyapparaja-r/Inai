package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

@Service
@ConditionalOnProperty(name = "app.verification.twilio-enabled", havingValue = "false", matchIfMissing = true)
public class DevUiVerificationProvider implements VerificationProvider {
    private static final Logger log = LoggerFactory.getLogger(DevUiVerificationProvider.class);

    @Override
    public void sendOtp(OtpChannel channel, String destination, String otpCode) {
        log.info("DevUiVerificationProvider dispatched {} OTP for verification (external Twilio disabled).", channel);
    }

    @Override
    public String providerName() {
        return "DEV_UI";
    }
}
