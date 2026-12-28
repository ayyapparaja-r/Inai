package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Conversation;
import com.inai.matrimony.repository.ConversationStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoConversationStore implements ConversationStore {
    private final ConversationMongoRepository repo;
    public MongoConversationStore(ConversationMongoRepository repo) { this.repo = repo; }

    @Override public Conversation save(Conversation c) { return repo.save(c); }
    @Override public Optional<Conversation> findById(String id) { return repo.findById(id); }
    @Override public Optional<Conversation> findByPairKey(String pairKey) { return repo.findByPairKey(pairKey); }
    @Override public List<Conversation> findByParticipantUserId(String userId) { return repo.findByParticipantUserIdsContainingOrderByLastMessageAtDesc(userId); }
}
