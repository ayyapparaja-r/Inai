package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.InterestStatus;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "interests")
@CompoundIndex(name = "idx_interest_pair", def = "{'senderUserId': 1, 'receiverUserId': 1}", unique = true)
public class Interest {
    @Id
    private String id;

    @Indexed
    private String senderUserId;
    private String senderProfileCode;

    @Indexed
    private String receiverUserId;
    private String receiverProfileCode;

    private InterestStatus status = InterestStatus.PENDING;
    private String message;
    private Instant createdAt;
    private Instant updatedAt;

    public Interest() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getSenderUserId() { return senderUserId; }
    public void setSenderUserId(String senderUserId) { this.senderUserId = senderUserId; }

    public String getSenderProfileCode() { return senderProfileCode; }
    public void setSenderProfileCode(String senderProfileCode) { this.senderProfileCode = senderProfileCode; }

    public String getReceiverUserId() { return receiverUserId; }
    public void setReceiverUserId(String receiverUserId) { this.receiverUserId = receiverUserId; }

    public String getReceiverProfileCode() { return receiverProfileCode; }
    public void setReceiverProfileCode(String receiverProfileCode) { this.receiverProfileCode = receiverProfileCode; }

    public InterestStatus getStatus() { return status; }
    public void setStatus(InterestStatus status) { this.status = status; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
