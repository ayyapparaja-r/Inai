package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.NotificationItem;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;

public interface NotificationMongoRepository extends MongoRepository<NotificationItem, String> {
    List<NotificationItem> findByUserIdOrderByCreatedAtDesc(String userId);
}
