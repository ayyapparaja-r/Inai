package com.inai.matrimony.repository;

import com.inai.matrimony.domain.ChatMessage;

import java.util.List;

public interface MessageStore {
    ChatMessage save(ChatMessage message);
    List<ChatMessage> findByConversationIdOrderByCreatedAtAsc(String conversationId);
    long count();
}
