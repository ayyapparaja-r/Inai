package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;

public interface VerificationProvider {
    void sendOtp(OtpChannel channel, String destination, String otpCode);
    String providerName();
}
