package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.OtpVerification;
import com.inai.matrimony.repository.OtpStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoOtpStore implements OtpStore {
    private final OtpMongoRepository repo;
    public MongoOtpStore(OtpMongoRepository repo) { this.repo = repo; }

    @Override public OtpVerification save(OtpVerification otp) { return repo.save(otp); }
    @Override public Optional<OtpVerification> findLatestByUserAndChannel(String userId, OtpChannel channel) {
        return repo.findFirstByUserIdAndChannelOrderByCreatedAtDesc(userId, channel);
    }
    @Override public List<OtpVerification> findByUserAndChannelSince(String userId, OtpChannel channel, Instant since) {
        return repo.findByUserIdAndChannelAndCreatedAtGreaterThanEqualOrderByCreatedAtDesc(userId, channel, since);
    }
    @Override public long countByUserAndChannelSince(String userId, OtpChannel channel, Instant since) {
        return repo.countByUserIdAndChannelAndCreatedAtGreaterThanEqual(userId, channel, since);
    }
}
