package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Conversation;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface ConversationMongoRepository extends MongoRepository<Conversation, String> {
    Optional<Conversation> findByPairKey(String pairKey);
    List<Conversation> findByParticipantUserIdsContainingOrderByLastMessageAtDesc(String userId);
}
