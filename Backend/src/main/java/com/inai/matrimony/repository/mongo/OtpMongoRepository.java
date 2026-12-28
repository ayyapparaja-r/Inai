package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.DomainEnums.OtpChannel;
import com.inai.matrimony.domain.OtpVerification;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface OtpMongoRepository extends MongoRepository<OtpVerification, String> {
    Optional<OtpVerification> findFirstByUserIdAndChannelOrderByCreatedAtDesc(String userId, OtpChannel channel);
    List<OtpVerification> findByUserIdAndChannelAndCreatedAtGreaterThanEqualOrderByCreatedAtDesc(
            String userId, OtpChannel channel, Instant since);
    long countByUserIdAndChannelAndCreatedAtGreaterThanEqual(
            String userId, OtpChannel channel, Instant since);
}
