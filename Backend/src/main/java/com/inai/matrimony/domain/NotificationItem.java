package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.NotificationType;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "notifications")
@CompoundIndex(name = "idx_notif_user_created", def = "{'userId': 1, 'createdAt': -1}")
public class NotificationItem {
    @Id
    private String id;
    private String userId;
    private NotificationType type;
    private String title;
    private String body;
    private String referenceId;
    private String referenceProfileCode;
    private boolean read;
    private Instant createdAt;

    public NotificationItem() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public NotificationType getType() { return type; }
    public void setType(NotificationType type) { this.type = type; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }

    public String getReferenceId() { return referenceId; }
    public void setReferenceId(String referenceId) { this.referenceId = referenceId; }

    public String getReferenceProfileCode() { return referenceProfileCode; }
    public void setReferenceProfileCode(String referenceProfileCode) { this.referenceProfileCode = referenceProfileCode; }

    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
