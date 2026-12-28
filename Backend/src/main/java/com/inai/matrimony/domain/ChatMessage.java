package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.MessageType;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "chat_messages")
@CompoundIndex(name = "idx_chat_conv_created", def = "{'conversationId': 1, 'createdAt': 1}")
public class ChatMessage {
    @Id
    private String id;
    private String conversationId;
    private String senderUserId;
    private String senderProfileCode;
    private String recipientUserId;
    private String content;
    private MessageType type = MessageType.TEXT;
    private boolean read;
    private Instant createdAt;

    public ChatMessage() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getConversationId() { return conversationId; }
    public void setConversationId(String conversationId) { this.conversationId = conversationId; }

    public String getSenderUserId() { return senderUserId; }
    public void setSenderUserId(String senderUserId) { this.senderUserId = senderUserId; }

    public String getSenderProfileCode() { return senderProfileCode; }
    public void setSenderProfileCode(String senderProfileCode) { this.senderProfileCode = senderProfileCode; }

    public String getRecipientUserId() { return recipientUserId; }
    public void setRecipientUserId(String recipientUserId) { this.recipientUserId = recipientUserId; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public MessageType getType() { return type; }
    public void setType(MessageType type) { this.type = type; }

    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
