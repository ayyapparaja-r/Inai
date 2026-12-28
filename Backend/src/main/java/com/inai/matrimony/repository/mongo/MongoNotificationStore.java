package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.NotificationItem;
import com.inai.matrimony.repository.NotificationStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@Profile("mongo")
public class MongoNotificationStore implements NotificationStore {
    private final NotificationMongoRepository repo;
    public MongoNotificationStore(NotificationMongoRepository repo) { this.repo = repo; }

    @Override public NotificationItem save(NotificationItem item) { return repo.save(item); }
    @Override public List<NotificationItem> findByUserIdOrderByCreatedAtDesc(String userId) { return repo.findByUserIdOrderByCreatedAtDesc(userId); }
}
