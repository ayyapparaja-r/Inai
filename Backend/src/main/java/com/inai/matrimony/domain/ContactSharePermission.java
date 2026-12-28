package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.ContactRequestStatus;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "contact_share_permissions")
@CompoundIndex(name = "idx_contact_owner_requester", def = "{'ownerUserId': 1, 'requesterUserId': 1}", unique = true)
public class ContactSharePermission {
    @Id
    private String id;

    @Indexed
    private String ownerUserId;
    private String ownerProfileCode;

    @Indexed
    private String requesterUserId;
    private String requesterProfileCode;

    private ContactRequestStatus status = ContactRequestStatus.PENDING;
    private String note;
    private Instant requestedAt;
    private Instant respondedAt;
    private Instant revokedAt;

    public ContactSharePermission() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getOwnerUserId() { return ownerUserId; }
    public void setOwnerUserId(String ownerUserId) { this.ownerUserId = ownerUserId; }

    public String getOwnerProfileCode() { return ownerProfileCode; }
    public void setOwnerProfileCode(String ownerProfileCode) { this.ownerProfileCode = ownerProfileCode; }

    public String getRequesterUserId() { return requesterUserId; }
    public void setRequesterUserId(String requesterUserId) { this.requesterUserId = requesterUserId; }

    public String getRequesterProfileCode() { return requesterProfileCode; }
    public void setRequesterProfileCode(String requesterProfileCode) { this.requesterProfileCode = requesterProfileCode; }

    public ContactRequestStatus getStatus() { return status; }
    public void setStatus(ContactRequestStatus status) { this.status = status; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public Instant getRequestedAt() { return requestedAt; }
    public void setRequestedAt(Instant requestedAt) { this.requestedAt = requestedAt; }

    public Instant getRespondedAt() { return respondedAt; }
    public void setRespondedAt(Instant respondedAt) { this.respondedAt = respondedAt; }

    public Instant getRevokedAt() { return revokedAt; }
    public void setRevokedAt(Instant revokedAt) { this.revokedAt = revokedAt; }
}
