package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.ChatMessage;
import com.inai.matrimony.repository.MessageStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockMessageStore implements MessageStore {
    private final ConcurrentHashMap<String, ChatMessage> store = new ConcurrentHashMap<>();

    @Override
    public ChatMessage save(ChatMessage message) {
        if (message.getId() == null || message.getId().isBlank()) {
            message.setId(UUID.randomUUID().toString());
        }
        store.put(message.getId(), message);
        return message;
    }

    @Override
    public List<ChatMessage> findByConversationIdOrderByCreatedAtAsc(String conversationId) {
        return store.values().stream()
                .filter(m -> conversationId.equals(m.getConversationId()))
                .sorted(Comparator.comparing(ChatMessage::getCreatedAt))
                .toList();
    }

    @Override
    public long count() {
        return store.size();
    }
}
