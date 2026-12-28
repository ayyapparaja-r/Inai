package com.inai.matrimony.domain;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Document(collection = "conversations")
@CompoundIndex(name = "idx_conv_pair", def = "{'pairKey': 1}", unique = true)
public class Conversation {
    @Id
    private String id;
    private String pairKey;
    private List<String> participantUserIds = new ArrayList<>();
    private List<String> participantProfileCodes = new ArrayList<>();
    private String lastMessageText;
    private Instant lastMessageAt;
    private String lastSenderUserId;
    private boolean blocked;
    private String blockedByUserId;
    private Instant createdAt;

    public Conversation() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getPairKey() { return pairKey; }
    public void setPairKey(String pairKey) { this.pairKey = pairKey; }

    public List<String> getParticipantUserIds() { return participantUserIds; }
    public void setParticipantUserIds(List<String> participantUserIds) {
        this.participantUserIds = participantUserIds != null ? participantUserIds : new ArrayList<>();
    }

    public List<String> getParticipantProfileCodes() { return participantProfileCodes; }
    public void setParticipantProfileCodes(List<String> participantProfileCodes) {
        this.participantProfileCodes = participantProfileCodes != null ? participantProfileCodes : new ArrayList<>();
    }

    public String getLastMessageText() { return lastMessageText; }
    public void setLastMessageText(String lastMessageText) { this.lastMessageText = lastMessageText; }

    public Instant getLastMessageAt() { return lastMessageAt; }
    public void setLastMessageAt(Instant lastMessageAt) { this.lastMessageAt = lastMessageAt; }

    public String getLastSenderUserId() { return lastSenderUserId; }
    public void setLastSenderUserId(String lastSenderUserId) { this.lastSenderUserId = lastSenderUserId; }

    public boolean isBlocked() { return blocked; }
    public void setBlocked(boolean blocked) { this.blocked = blocked; }

    public String getBlockedByUserId() { return blockedByUserId; }
    public void setBlockedByUserId(String blockedByUserId) { this.blockedByUserId = blockedByUserId; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
