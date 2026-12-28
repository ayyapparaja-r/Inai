package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.Conversation;
import com.inai.matrimony.repository.ConversationStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockConversationStore implements ConversationStore {
    private final ConcurrentHashMap<String, Conversation> store = new ConcurrentHashMap<>();

    @Override
    public Conversation save(Conversation conversation) {
        if (conversation.getId() == null || conversation.getId().isBlank()) {
            conversation.setId(UUID.randomUUID().toString());
        }
        store.put(conversation.getId(), conversation);
        return conversation;
    }

    @Override
    public Optional<Conversation> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<Conversation> findByPairKey(String pairKey) {
        return store.values().stream()
                .filter(c -> pairKey.equals(c.getPairKey()))
                .findFirst();
    }

    @Override
    public List<Conversation> findByParticipantUserId(String userId) {
        return store.values().stream()
                .filter(c -> c.getParticipantUserIds().contains(userId))
                .sorted(Comparator.comparing(
                        c -> c.getLastMessageAt() != null ? c.getLastMessageAt() : c.getCreatedAt(),
                        Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }
}
