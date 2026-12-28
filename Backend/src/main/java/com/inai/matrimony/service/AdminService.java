package com.inai.matrimony.service;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.AuditLog;
import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.DomainEnums.ContactRequestStatus;
import com.inai.matrimony.domain.DomainEnums.InterestStatus;
import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.DomainEnums.ModerationStatus;
import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.MasterDataItem;
import com.inai.matrimony.domain.PhotoItem;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.AdminDtos.AdminUserDto;
import com.inai.matrimony.dto.AdminDtos.AuditLogDto;
import com.inai.matrimony.dto.AdminDtos.DashboardMetricsDto;
import com.inai.matrimony.dto.AdminDtos.MasterDataDto;
import com.inai.matrimony.dto.AdminDtos.MasterDataRequest;
import com.inai.matrimony.dto.AdminDtos.PhotoModerationItemDto;
import com.inai.matrimony.dto.AdminDtos.PhotoModerationRequest;
import com.inai.matrimony.dto.AdminDtos.ReportActionRequest;
import com.inai.matrimony.dto.AdminDtos.UserStatusUpdateRequest;
import com.inai.matrimony.dto.EngagementDtos.ReportDto;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.AuditLogStore;
import com.inai.matrimony.repository.ContactShareStore;
import com.inai.matrimony.repository.InterestStore;
import com.inai.matrimony.repository.MasterDataStore;
import com.inai.matrimony.repository.MessageStore;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.ReportStore;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class AdminService {
    private final UserStore userStore;
    private final ProfileStore profileStore;
    private final InterestStore interestStore;
    private final ContactShareStore contactShareStore;
    private final ReportStore reportStore;
    private final MasterDataStore masterDataStore;
    private final MessageStore messageStore;
    private final AuditLogStore auditLogStore;
    private final AuditService auditService;
    private final NotificationService notificationService;
    private final MasterDataService masterDataService;

    public AdminService(UserStore userStore,
                        ProfileStore profileStore,
                        InterestStore interestStore,
                        ContactShareStore contactShareStore,
                        ReportStore reportStore,
                        MasterDataStore masterDataStore,
                        MessageStore messageStore,
                        AuditLogStore auditLogStore,
                        AuditService auditService,
                        NotificationService notificationService,
                        MasterDataService masterDataService) {
        this.userStore = userStore;
        this.profileStore = profileStore;
        this.interestStore = interestStore;
        this.contactShareStore = contactShareStore;
        this.reportStore = reportStore;
        this.masterDataStore = masterDataStore;
        this.messageStore = messageStore;
        this.auditLogStore = auditLogStore;
        this.auditService = auditService;
        this.notificationService = notificationService;
        this.masterDataService = masterDataService;
    }

    public DashboardMetricsDto getMetrics() {
        List<User> users = userStore.findAll();
        long activeUsers = users.stream().filter(u -> u.getStatus() == AccountStatus.ACTIVE).count();
        long suspendedUsers = users.stream().filter(u -> u.getStatus() == AccountStatus.SUSPENDED).count();
        long dualVerified = users.stream().filter(User::isDualVerified).count();

        List<Profile> profiles = profileStore.findAll();
        long pendingPhotos = profiles.stream()
                .flatMap(p -> p.getPhotos().stream())
                .filter(ph -> ph.getModerationStatus() == ModerationStatus.PENDING)
                .count();

        long openReports = reportStore.findByStatus(ReportStatus.OPEN).size();
        var interests = interestStore.findAll();
        long acceptedInterests = interests.stream().filter(i -> i.getStatus() == InterestStatus.ACCEPTED).count();
        long activeContactShares = contactShareStore.findAll().stream()
                .filter(p -> p.getStatus() == ContactRequestStatus.APPROVED).count();

        return new DashboardMetricsDto(
                users.size(), activeUsers, suspendedUsers, dualVerified,
                profiles.size(), pendingPhotos, openReports,
                interests.size(), acceptedInterests, activeContactShares,
                messageStore.count(), auditLogStore.findAllOrderByCreatedAtDesc().size()
        );
    }

    public List<AdminUserDto> listUsers(String search, AccountStatus status) {
        String q = search == null ? "" : search.trim().toLowerCase();
        return userStore.findAll().stream()
                .filter(u -> status == null || u.getStatus() == status)
                .map(u -> {
                    Profile p = profileStore.findByUserId(u.getId()).orElse(null);
                    return new AdminUserDto(
                            u.getId(), u.getProfileCode(),
                            p != null ? p.getFullName() : u.getEmail(),
                            u.getEmail(), u.getMobileNumber(), u.getRole(), u.getStatus(),
                            u.isMobileVerified(), u.isEmailVerified(),
                            p != null ? p.getReligion() : null,
                            p != null ? p.getMotherTongue() : null,
                            p != null ? p.getCity() : null,
                            p != null ? p.getCompletionPercent() : 0,
                            u.getCreatedAt(), u.getLastLoginAt()
                    );
                })
                .filter(dto -> q.isEmpty()
                        || contains(dto.email(), q)
                        || contains(dto.fullName(), q)
                        || contains(dto.profileCode(), q)
                        || contains(dto.mobileNumber(), q))
                .sorted(Comparator.comparing(AdminUserDto::createdAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }

    public AdminUserDto updateUserStatus(UserPrincipal actor, String userId, UserStatusUpdateRequest req, String ip) {
        User user = userStore.findById(userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "error.not_found"));
        AccountStatus oldStatus = user.getStatus();
        user.setStatus(req.status());
        user.setUpdatedAt(Instant.now());
        userStore.save(user);

        auditService.logAdminAction(
                actor, "USER_STATUS_UPDATE", "USER", user.getId(),
                "Updated user " + user.getEmail() + " from " + oldStatus + " to " + req.status(),
                Map.of("oldStatus", oldStatus.name(), "newStatus", req.status().name(),
                        "reason", req.reason() != null ? req.reason() : ""),
                ip
        );

        Profile p = profileStore.findByUserId(user.getId()).orElse(null);
        return new AdminUserDto(
                user.getId(), user.getProfileCode(),
                p != null ? p.getFullName() : user.getEmail(),
                user.getEmail(), user.getMobileNumber(), user.getRole(), user.getStatus(),
                user.isMobileVerified(), user.isEmailVerified(),
                p != null ? p.getReligion() : null,
                p != null ? p.getMotherTongue() : null,
                p != null ? p.getCity() : null,
                p != null ? p.getCompletionPercent() : 0,
                user.getCreatedAt(), user.getLastLoginAt()
        );
    }

    public List<PhotoModerationItemDto> listPhotosForModeration(ModerationStatus statusFilter) {
        ModerationStatus effective = statusFilter;
        List<PhotoModerationItemDto> items = new ArrayList<>();
        for (Profile p : profileStore.findAll()) {
            for (PhotoItem ph : p.getPhotos()) {
                if (effective == null || ph.getModerationStatus() == effective) {
                    items.add(new PhotoModerationItemDto(
                            ph.getId(), p.getProfileCode(), p.getFullName(), p.getUserId(),
                            ph.getUrl(), ph.getCaption(), ph.getModerationStatus(),
                            ph.getRejectionReason(), ph.getUploadedAt()
                    ));
                }
            }
        }
        items.sort(Comparator.comparing(PhotoModerationItemDto::uploadedAt, Comparator.nullsLast(Comparator.reverseOrder())));
        return items;
    }

    public PhotoModerationItemDto moderatePhoto(UserPrincipal actor, String photoId, PhotoModerationRequest req, String ip) {
        String action = req.action().trim().toUpperCase();
        ModerationStatus newStatus = switch (action) {
            case "APPROVE", "APPROVED" -> ModerationStatus.APPROVED;
            case "REJECT", "REJECTED" -> ModerationStatus.REJECTED;
            default -> throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_ACTION", "error.bad_request");
        };

        for (Profile p : profileStore.findAll()) {
            for (PhotoItem ph : p.getPhotos()) {
                if (photoId.equals(ph.getId())) {
                    ph.setModerationStatus(newStatus);
                    ph.setRejectionReason(newStatus == ModerationStatus.REJECTED ? req.reason() : null);
                    ph.setModeratedAt(Instant.now());
                    ph.setModeratedBy(actor.getEmail());
                    profileStore.save(p);

                    auditService.logAdminAction(
                            actor, "PHOTO_MODERATION", "PHOTO", photoId,
                            "Photo " + photoId + " on " + p.getProfileCode() + " marked " + newStatus,
                            Map.of("profileCode", p.getProfileCode(), "status", newStatus.name(),
                                    "reason", req.reason() != null ? req.reason() : ""),
                            ip
                    );

                    notificationService.notify(
                            p.getUserId(),
                            NotificationType.PHOTO_MODERATED,
                            "Photo Review Update",
                            "Your photo was " + newStatus.name().toLowerCase() + " by moderation.",
                            photoId, p.getProfileCode()
                    );

                    return new PhotoModerationItemDto(
                            ph.getId(), p.getProfileCode(), p.getFullName(), p.getUserId(),
                            ph.getUrl(), ph.getCaption(), ph.getModerationStatus(),
                            ph.getRejectionReason(), ph.getUploadedAt()
                    );
                }
            }
        }
        throw new ApiException(HttpStatus.NOT_FOUND, "PHOTO_NOT_FOUND", "error.not_found");
    }

    public List<ReportDto> listReports(ReportStatus status) {
        List<AbuseReport> list = status == null ? reportStore.findAll() : reportStore.findByStatus(status);
        return list.stream().map(EngagementService::toReportDto).toList();
    }

    public ReportDto handleReport(UserPrincipal actor, String reportId, ReportActionRequest req, String ip) {
        AbuseReport report = reportStore.findById(reportId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND", "error.not_found"));
        report.setStatus(req.status());
        report.setResolutionNote(req.resolutionNote());
        report.setHandledByAdminId(actor.getUserId());
        report.setUpdatedAt(Instant.now());
        report = reportStore.save(report);

        auditService.logAdminAction(
                actor, "REPORT_UPDATE", "REPORT", report.getId(),
                "Report " + report.getId() + " set to " + req.status(),
                Map.of("status", req.status().name(), "note", req.resolutionNote() != null ? req.resolutionNote() : ""),
                ip
        );

        return EngagementService.toReportDto(report);
    }

    public List<MasterDataDto> listMasterData(MasterDataCategory category, Locale locale) {
        String lang = masterDataService.resolveLang(locale);
        List<MasterDataItem> list = category == null
                ? masterDataStore.findAll() : masterDataStore.findByCategory(category);
        return list.stream().map(i -> masterDataService.toDto(i, lang)).toList();
    }

    public MasterDataDto createMasterData(UserPrincipal actor, MasterDataRequest req, Locale locale, String ip) {
        if (masterDataStore.findByCategoryAndKey(req.category(), req.key()).isPresent()) {
            throw new ApiException(HttpStatus.CONFLICT, "DUPLICATE_MASTER_DATA", "error.bad_request");
        }
        MasterDataItem item = new MasterDataItem();
        item.setCategory(req.category());
        item.setKey(req.key().trim());
        item.setParentKey(req.parentKey());
        item.setLabels(req.labels());
        item.setSortOrder(req.sortOrder() != null ? req.sortOrder() : 100);
        item.setActive(req.active() == null || req.active());
        item = masterDataStore.save(item);

        auditService.logAdminAction(
                actor, "MASTER_DATA_CREATE", "MASTER_DATA", item.getId(),
                "Created master data " + item.getCategory() + ":" + item.getKey(),
                Map.of("category", item.getCategory().name(), "key", item.getKey()),
                ip
        );
        return masterDataService.toDto(item, masterDataService.resolveLang(locale));
    }

    public MasterDataDto updateMasterData(UserPrincipal actor, String id, MasterDataRequest req, Locale locale, String ip) {
        MasterDataItem item = masterDataStore.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "error.not_found"));
        if (req.category() != null) item.setCategory(req.category());
        if (req.key() != null && !req.key().isBlank()) item.setKey(req.key().trim());
        item.setParentKey(req.parentKey());
        if (req.labels() != null) item.setLabels(req.labels());
        if (req.sortOrder() != null) item.setSortOrder(req.sortOrder());
        if (req.active() != null) item.setActive(req.active());
        item = masterDataStore.save(item);

        auditService.logAdminAction(
                actor, "MASTER_DATA_UPDATE", "MASTER_DATA", item.getId(),
                "Updated master data " + item.getCategory() + ":" + item.getKey(),
                Map.of("category", item.getCategory().name(), "key", item.getKey()),
                ip
        );
        return masterDataService.toDto(item, masterDataService.resolveLang(locale));
    }

    public void deleteMasterData(UserPrincipal actor, String id, String ip) {
        MasterDataItem item = masterDataStore.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "error.not_found"));
        masterDataStore.deleteById(id);

        auditService.logAdminAction(
                actor, "MASTER_DATA_DELETE", "MASTER_DATA", id,
                "Deleted master data " + item.getCategory() + ":" + item.getKey(),
                Map.of("category", item.getCategory().name(), "key", item.getKey()),
                ip
        );
    }

    public List<AuditLogDto> listAuditLogs() {
        return auditLogStore.findAllOrderByCreatedAtDesc().stream()
                .map(this::toAuditDto)
                .toList();
    }

    private AuditLogDto toAuditDto(AuditLog a) {
        return new AuditLogDto(
                a.getId(), a.getActorUserId(), a.getActorEmail(), a.getActorRole(),
                a.getAction(), a.getTargetType(), a.getTargetId(), a.getSummary(),
                a.getMetadata(), a.getIpAddress(), a.getCreatedAt()
        );
    }

    private boolean contains(String val, String q) {
        return val != null && val.toLowerCase().contains(q);
    }
}
