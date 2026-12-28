package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.ChatMessage;
import com.inai.matrimony.repository.MessageStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@Profile("mongo")
public class MongoMessageStore implements MessageStore {
    private final MessageMongoRepository repo;
    public MongoMessageStore(MessageMongoRepository repo) { this.repo = repo; }

    @Override public ChatMessage save(ChatMessage m) { return repo.save(m); }
    @Override public List<ChatMessage> findByConversationIdOrderByCreatedAtAsc(String cid) { return repo.findByConversationIdOrderByCreatedAtAsc(cid); }
    @Override public long count() { return repo.count(); }
}
