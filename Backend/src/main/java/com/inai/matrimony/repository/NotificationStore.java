package com.inai.matrimony.repository;

import com.inai.matrimony.domain.NotificationItem;

import java.util.List;

public interface NotificationStore {
    NotificationItem save(NotificationItem item);
    List<NotificationItem> findByUserIdOrderByCreatedAtDesc(String userId);
}
