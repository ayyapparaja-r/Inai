package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Interest;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface InterestMongoRepository extends MongoRepository<Interest, String> {
    Optional<Interest> findBySenderUserIdAndReceiverUserId(String senderUserId, String receiverUserId);
    List<Interest> findBySenderUserId(String senderUserId);
    List<Interest> findByReceiverUserId(String receiverUserId);
}
