package com.inai.matrimony.domain;

import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "shortlist_views")
@CompoundIndex(name = "idx_shortlist_view_pair", def = "{'actorUserId': 1, 'targetUserId': 1}", unique = true)
public class ShortlistView {
    @Id
    private String id;
    private String actorUserId;
    private String targetUserId;
    private String targetProfileCode;
    private boolean shortlisted;
    private Instant shortlistedAt;
    private Instant lastViewedAt;
    private int viewCount;

    public ShortlistView() {}

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getActorUserId() { return actorUserId; }
    public void setActorUserId(String actorUserId) { this.actorUserId = actorUserId; }

    public String getTargetUserId() { return targetUserId; }
    public void setTargetUserId(String targetUserId) { this.targetUserId = targetUserId; }

    public String getTargetProfileCode() { return targetProfileCode; }
    public void setTargetProfileCode(String targetProfileCode) { this.targetProfileCode = targetProfileCode; }

    public boolean isShortlisted() { return shortlisted; }
    public void setShortlisted(boolean shortlisted) { this.shortlisted = shortlisted; }

    public Instant getShortlistedAt() { return shortlistedAt; }
    public void setShortlistedAt(Instant shortlistedAt) { this.shortlistedAt = shortlistedAt; }

    public Instant getLastViewedAt() { return lastViewedAt; }
    public void setLastViewedAt(Instant lastViewedAt) { this.lastViewedAt = lastViewedAt; }

    public int getViewCount() { return viewCount; }
    public void setViewCount(int viewCount) { this.viewCount = viewCount; }
}
