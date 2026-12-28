package com.inai.matrimony.repository;

import com.inai.matrimony.domain.Conversation;

import java.util.List;
import java.util.Optional;

public interface ConversationStore {
    Conversation save(Conversation conversation);
    Optional<Conversation> findById(String id);
    Optional<Conversation> findByPairKey(String pairKey);
    List<Conversation> findByParticipantUserId(String userId);
}
