package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.NotificationItem;
import com.inai.matrimony.dto.EngagementDtos.NotificationDto;
import com.inai.matrimony.repository.NotificationStore;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;

@Service
public class NotificationService {
    private final NotificationStore notificationStore;
    private final SimpMessagingTemplate messagingTemplate;

    public NotificationService(NotificationStore notificationStore, SimpMessagingTemplate messagingTemplate) {
        this.notificationStore = notificationStore;
        this.messagingTemplate = messagingTemplate;
    }

    public NotificationDto notify(String userId,
                                  NotificationType type,
                                  String title,
                                  String body,
                                  String referenceId,
                                  String referenceProfileCode) {
        NotificationItem item = new NotificationItem();
        item.setUserId(userId);
        item.setType(type);
        item.setTitle(title);
        item.setBody(body);
        item.setReferenceId(referenceId);
        item.setReferenceProfileCode(referenceProfileCode);
        item.setRead(false);
        item.setCreatedAt(Instant.now());
        NotificationItem saved = notificationStore.save(item);

        NotificationDto dto = toDto(saved);
        try {
            messagingTemplate.convertAndSendToUser(userId, "/queue/notifications", dto);
        } catch (Exception ignored) {
            // Non-blocking best-effort real-time push.
        }
        return dto;
    }

    public List<NotificationDto> getForUser(String userId) {
        return notificationStore.findByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(this::toDto)
                .toList();
    }

    private NotificationDto toDto(NotificationItem n) {
        return new NotificationDto(
                n.getId(), n.getType(), n.getTitle(), n.getBody(),
                n.getReferenceId(), n.getReferenceProfileCode(), n.isRead(), n.getCreatedAt()
        );
    }
}
