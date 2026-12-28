package com.inai.matrimony.dto;

import com.inai.matrimony.domain.DomainEnums.MessageType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.time.Instant;

public final class ChatDtos {
    private ChatDtos() {}

    public record ConversationDto(
            String id,
            String counterpartProfileCode,
            String counterpartName,
            String counterpartCity,
            String counterpartPhotoUrl,
            String lastMessageText,
            Instant lastMessageAt,
            boolean blocked,
            String blockedByUserId,
            boolean contactVisible
    ) {}

    public record SendMessageRequest(
            @NotBlank @Size(max = 2000) String content
    ) {}

    public record StompChatMessage(
            @NotBlank String conversationId,
            @NotBlank @Size(max = 2000) String content
    ) {}

    public record ChatMessageDto(
            String id,
            String conversationId,
            String senderProfileCode,
            String senderUserId,
            String recipientUserId,
            String content,
            MessageType type,
            boolean read,
            Instant createdAt
    ) {}
}
