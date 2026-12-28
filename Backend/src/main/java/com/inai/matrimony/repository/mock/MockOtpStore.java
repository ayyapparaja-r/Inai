package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.OtpVerification;
import com.inai.matrimony.repository.OtpStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockOtpStore implements OtpStore {
    private final ConcurrentHashMap<String, OtpVerification> store = new ConcurrentHashMap<>();

    @Override
    public OtpVerification save(OtpVerification otp) {
        if (otp.getId() == null || otp.getId().isBlank()) {
            otp.setId(UUID.randomUUID().toString());
        }
        store.put(otp.getId(), otp);
        return otp;
    }

    @Override
    public Optional<OtpVerification> findLatestByUserAndChannel(String userId, OtpChannel channel) {
        return store.values().stream()
                .filter(o -> userId.equals(o.getUserId()) && channel == o.getChannel())
                .max(Comparator.comparing(OtpVerification::getCreatedAt));
    }

    @Override
    public List<OtpVerification> findByUserAndChannelSince(String userId, OtpChannel channel, Instant since) {
        return store.values().stream()
                .filter(o -> userId.equals(o.getUserId()) && channel == o.getChannel()
                        && o.getCreatedAt() != null && !o.getCreatedAt().isBefore(since))
                .sorted(Comparator.comparing(OtpVerification::getCreatedAt).reversed())
                .toList();
    }

    @Override
    public long countByUserAndChannelSince(String userId, OtpChannel channel, Instant since) {
        return store.values().stream()
                .filter(o -> userId.equals(o.getUserId()) && channel == o.getChannel()
                        && o.getCreatedAt() != null && !o.getCreatedAt().isBefore(since))
                .count();
    }
}
