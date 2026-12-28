package com.inai.matrimony.service;

import com.inai.matrimony.domain.ChatMessage;
import com.inai.matrimony.domain.Conversation;
import com.inai.matrimony.domain.DomainEnums.MessageType;
import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.dto.ChatDtos.ChatMessageDto;
import com.inai.matrimony.dto.ChatDtos.ConversationDto;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.ConversationStore;
import com.inai.matrimony.repository.MessageStore;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.http.HttpStatus;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class ChatService {
    private final ConversationStore conversationStore;
    private final MessageStore messageStore;
    private final ProfileStore profileStore;
    private final ContactPrivacyMapper contactPrivacyMapper;
    private final NotificationService notificationService;
    private final SimpMessagingTemplate messagingTemplate;

    public ChatService(ConversationStore conversationStore,
                       MessageStore messageStore,
                       ProfileStore profileStore,
                       ContactPrivacyMapper contactPrivacyMapper,
                       NotificationService notificationService,
                       SimpMessagingTemplate messagingTemplate) {
        this.conversationStore = conversationStore;
        this.messageStore = messageStore;
        this.profileStore = profileStore;
        this.contactPrivacyMapper = contactPrivacyMapper;
        this.notificationService = notificationService;
        this.messagingTemplate = messagingTemplate;
    }

    public List<ConversationDto> listConversations(UserPrincipal actor) {
        return conversationStore.findByParticipantUserId(actor.getUserId()).stream()
                .map(c -> toConversationDto(c, actor.getUserId()))
                .toList();
    }

    public ConversationDto startOrGetConversation(UserPrincipal actor, String targetProfileCode) {
        Profile target = profileStore.findByProfileCodeIgnoreCase(targetProfileCode)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "PROFILE_NOT_FOUND", "profile.not_found"));
        if (actor.getUserId().equals(target.getUserId())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "SELF_ACTION", "error.bad_request");
        }
        String pairKey = buildPairKey(actor.getUserId(), target.getUserId());
        Conversation conv = conversationStore.findByPairKey(pairKey)
                .orElseGet(() -> {
                    Conversation created = new Conversation();
                    created.setPairKey(pairKey);
                    created.setParticipantUserIds(List.of(actor.getUserId(), target.getUserId()));
                    created.setParticipantProfileCodes(List.of(actor.getProfileCode(), target.getProfileCode()));
                    created.setCreatedAt(Instant.now());
                    return conversationStore.save(created);
                });
        return toConversationDto(conv, actor.getUserId());
    }

    public List<ChatMessageDto> getMessages(UserPrincipal actor, String conversationId) {
        Conversation conv = requireMemberConversation(actor.getUserId(), conversationId);
        return messageStore.findByConversationIdOrderByCreatedAtAsc(conv.getId()).stream()
                .map(this::toMessageDto)
                .toList();
    }

    public ChatMessageDto sendMessage(UserPrincipal actor, String conversationId, String content) {
        Conversation conv = requireMemberConversation(actor.getUserId(), conversationId);
        if (conv.isBlocked()) {
            throw new ApiException(HttpStatus.FORBIDDEN, "CONVERSATION_BLOCKED", "chat.conversation_blocked");
        }
        String recipientUserId = conv.getParticipantUserIds().stream()
                .filter(id -> !id.equals(actor.getUserId()))
                .findFirst()
                .orElse(actor.getUserId());

        Instant now = Instant.now();
        ChatMessage msg = new ChatMessage();
        msg.setConversationId(conv.getId());
        msg.setSenderUserId(actor.getUserId());
        msg.setSenderProfileCode(actor.getProfileCode());
        msg.setRecipientUserId(recipientUserId);
        msg.setContent(content.trim());
        msg.setType(MessageType.TEXT);
        msg.setRead(false);
        msg.setCreatedAt(now);
        msg = messageStore.save(msg);

        conv.setLastMessageText(msg.getContent());
        conv.setLastMessageAt(now);
        conv.setLastSenderUserId(actor.getUserId());
        conversationStore.save(conv);

        ChatMessageDto dto = toMessageDto(msg);
        try {
            messagingTemplate.convertAndSendToUser(recipientUserId, "/queue/messages", dto);
            messagingTemplate.convertAndSendToUser(actor.getUserId(), "/queue/messages", dto);
        } catch (Exception ignored) {}

        notificationService.notify(
                recipientUserId,
                NotificationType.NEW_MESSAGE,
                "New Message",
                "Message from " + actor.getProfileCode(),
                conv.getId(),
                actor.getProfileCode()
        );

        return dto;
    }

    public ConversationDto blockConversation(UserPrincipal actor, String conversationId) {
        Conversation conv = requireMemberConversation(actor.getUserId(), conversationId);
        conv.setBlocked(true);
        conv.setBlockedByUserId(actor.getUserId());
        conv = conversationStore.save(conv);
        return toConversationDto(conv, actor.getUserId());
    }

    private Conversation requireMemberConversation(String userId, String conversationId) {
        Conversation conv = conversationStore.findById(conversationId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CONVERSATION_NOT_FOUND", "chat.not_found"));
        if (!conv.getParticipantUserIds().contains(userId)) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "auth.forbidden");
        }
        return conv;
    }

    private ConversationDto toConversationDto(Conversation conv, String viewerUserId) {
        String counterpartUserId = conv.getParticipantUserIds().stream()
                .filter(id -> !id.equals(viewerUserId))
                .findFirst()
                .orElse(viewerUserId);
        Profile cp = profileStore.findByUserId(counterpartUserId).orElse(null);
        boolean contactVisible = contactPrivacyMapper.isContactVisible(viewerUserId, counterpartUserId);
        return new ConversationDto(
                conv.getId(),
                cp != null ? cp.getProfileCode() : counterpartUserId,
                cp != null ? cp.getFullName() : counterpartUserId,
                cp != null ? cp.getCity() : null,
                DiscoveryService.primaryApprovedPhoto(cp),
                conv.getLastMessageText(),
                conv.getLastMessageAt(),
                conv.isBlocked(),
                conv.getBlockedByUserId(),
                contactVisible
        );
    }

    private ChatMessageDto toMessageDto(ChatMessage m) {
        return new ChatMessageDto(
                m.getId(), m.getConversationId(), m.getSenderProfileCode(),
                m.getSenderUserId(), m.getRecipientUserId(), m.getContent(),
                m.getType(), m.isRead(), m.getCreatedAt()
        );
    }

    private String buildPairKey(String a, String b) {
        return a.compareTo(b) < 0 ? a + ":" + b : b + ":" + a;
    }
}
