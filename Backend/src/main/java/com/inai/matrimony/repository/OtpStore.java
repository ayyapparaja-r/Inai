package com.inai.matrimony.repository;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.OtpVerification;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface OtpStore {
    OtpVerification save(OtpVerification otp);
    Optional<OtpVerification> findLatestByUserAndChannel(String userId, OtpChannel channel);
    List<OtpVerification> findByUserAndChannelSince(String userId, OtpChannel channel, Instant since);
    long countByUserAndChannelSince(String userId, OtpChannel channel, Instant since);
}
