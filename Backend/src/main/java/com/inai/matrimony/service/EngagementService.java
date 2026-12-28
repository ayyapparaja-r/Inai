package com.inai.matrimony.service;

import com.inai.matrimony.domain.AbuseReport;
import com.inai.matrimony.domain.ContactSharePermission;
import com.inai.matrimony.domain.DomainEnums.ContactRequestStatus;
import com.inai.matrimony.domain.DomainEnums.InterestStatus;
import com.inai.matrimony.domain.DomainEnums.NotificationType;
import com.inai.matrimony.domain.DomainEnums.ReportStatus;
import com.inai.matrimony.domain.Interest;
import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.domain.ShortlistView;
import com.inai.matrimony.dto.EngagementDtos.ContactPermissionDto;
import com.inai.matrimony.dto.EngagementDtos.InterestDto;
import com.inai.matrimony.dto.EngagementDtos.ReportCreateRequest;
import com.inai.matrimony.dto.EngagementDtos.ReportDto;
import com.inai.matrimony.dto.EngagementDtos.VisitorDto;
import com.inai.matrimony.exception.ApiException;
import com.inai.matrimony.repository.ContactShareStore;
import com.inai.matrimony.repository.InterestStore;
import com.inai.matrimony.repository.ProfileStore;
import com.inai.matrimony.repository.ReportStore;
import com.inai.matrimony.repository.ShortlistViewStore;
import com.inai.matrimony.security.UserPrincipal;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;

@Service
public class EngagementService {
    private final ProfileStore profileStore;
    private final InterestStore interestStore;
    private final ContactShareStore contactShareStore;
    private final ShortlistViewStore shortlistViewStore;
    private final ReportStore reportStore;
    private final NotificationService notificationService;

    public EngagementService(ProfileStore profileStore,
                             InterestStore interestStore,
                             ContactShareStore contactShareStore,
                             ShortlistViewStore shortlistViewStore,
                             ReportStore reportStore,
                             NotificationService notificationService) {
        this.profileStore = profileStore;
        this.interestStore = interestStore;
        this.contactShareStore = contactShareStore;
        this.shortlistViewStore = shortlistViewStore;
        this.reportStore = reportStore;
        this.notificationService = notificationService;
    }

    // --- Interests ---

    public InterestDto sendInterest(UserPrincipal actor, String targetProfileCode, String message) {
        Profile target = requireProfile(targetProfileCode);
        if (actor.getUserId().equals(target.getUserId())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "SELF_ACTION", "interest.self");
        }
        Optional<Interest> existing = interestStore.findBySenderAndReceiver(actor.getUserId(), target.getUserId());
        if (existing.isPresent() && existing.get().getStatus() != InterestStatus.WITHDRAWN
                && existing.get().getStatus() != InterestStatus.DECLINED) {
            throw new ApiException(HttpStatus.CONFLICT, "DUPLICATE_INTEREST", "interest.duplicate");
        }

        Instant now = Instant.now();
        Interest interest = existing.orElseGet(Interest::new);
        interest.setSenderUserId(actor.getUserId());
        interest.setSenderProfileCode(actor.getProfileCode());
        interest.setReceiverUserId(target.getUserId());
        interest.setReceiverProfileCode(target.getProfileCode());
        interest.setStatus(InterestStatus.PENDING);
        interest.setMessage(message);
        if (interest.getCreatedAt() == null) interest.setCreatedAt(now);
        interest.setUpdatedAt(now);
        interest = interestStore.save(interest);

        notificationService.notify(
                target.getUserId(),
                NotificationType.INTEREST_RECEIVED,
                "New Interest Received",
                "Member " + actor.getProfileCode() + " sent you an interest.",
                interest.getId(),
                actor.getProfileCode()
        );

        return toInterestDto(interest, actor.getUserId());
    }

    public InterestDto actOnInterest(UserPrincipal actor, String interestId, String rawAction) {
        Interest interest = interestStore.findById(interestId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "INTEREST_NOT_FOUND", "interest.not_found"));

        String action = rawAction == null ? "" : rawAction.trim().toUpperCase();
        Instant now = Instant.now();

        switch (action) {
            case "ACCEPT" -> {
                requireParty(actor.getUserId(), interest.getReceiverUserId());
                interest.setStatus(InterestStatus.ACCEPTED);
                notificationService.notify(
                        interest.getSenderUserId(),
                        NotificationType.INTEREST_ACCEPTED,
                        "Interest Accepted",
                        "Member " + actor.getProfileCode() + " accepted your interest.",
                        interest.getId(),
                        actor.getProfileCode()
                );
            }
            case "DECLINE" -> {
                requireParty(actor.getUserId(), interest.getReceiverUserId());
                interest.setStatus(InterestStatus.DECLINED);
            }
            case "WITHDRAW" -> {
                requireParty(actor.getUserId(), interest.getSenderUserId());
                interest.setStatus(InterestStatus.WITHDRAWN);
            }
            default -> throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_ACTION", "error.bad_request");
        }

        interest.setUpdatedAt(now);
        interest = interestStore.save(interest);
        return toInterestDto(interest, actor.getUserId());
    }

    public List<InterestDto> listInterests(UserPrincipal actor, String tab) {
        String t = tab == null ? "received" : tab.trim().toLowerCase();
        List<Interest> list = switch (t) {
            case "sent" -> interestStore.findBySenderUserId(actor.getUserId());
            case "accepted" -> {
                List<Interest> merged = new ArrayList<>();
                merged.addAll(interestStore.findBySenderUserId(actor.getUserId()));
                merged.addAll(interestStore.findByReceiverUserId(actor.getUserId()));
                yield merged.stream().filter(i -> i.getStatus() == InterestStatus.ACCEPTED).toList();
            }
            default -> interestStore.findByReceiverUserId(actor.getUserId());
        };
        return list.stream()
                .sorted(Comparator.comparing(Interest::getUpdatedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .map(i -> toInterestDto(i, actor.getUserId()))
                .toList();
    }

    // --- Contact Requests (Owner-Only APPROVE | DECLINE | REVOKE) ---

    public ContactPermissionDto requestContact(UserPrincipal actor, String targetProfileCode, String note) {
        Profile target = requireProfile(targetProfileCode);
        if (actor.getUserId().equals(target.getUserId())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "SELF_ACTION", "contact.request.self");
        }

        Optional<ContactSharePermission> existing =
                contactShareStore.findByOwnerAndRequester(target.getUserId(), actor.getUserId());
        if (existing.isPresent() && (existing.get().getStatus() == ContactRequestStatus.PENDING
                || existing.get().getStatus() == ContactRequestStatus.APPROVED)) {
            throw new ApiException(HttpStatus.CONFLICT, "DUPLICATE_CONTACT_REQUEST", "contact.request.duplicate");
        }

        Instant now = Instant.now();
        ContactSharePermission perm = existing.orElseGet(ContactSharePermission::new);
        perm.setOwnerUserId(target.getUserId());
        perm.setOwnerProfileCode(target.getProfileCode());
        perm.setRequesterUserId(actor.getUserId());
        perm.setRequesterProfileCode(actor.getProfileCode());
        perm.setStatus(ContactRequestStatus.PENDING);
        perm.setNote(note);
        perm.setRequestedAt(now);
        perm.setRespondedAt(null);
        perm.setRevokedAt(null);
        perm = contactShareStore.save(perm);

        notificationService.notify(
                target.getUserId(),
                NotificationType.CONTACT_REQUEST_RECEIVED,
                "Contact Share Request",
                "Member " + actor.getProfileCode() + " requested access to your contact details.",
                perm.getId(),
                actor.getProfileCode()
        );

        return toContactDto(perm, actor.getUserId());
    }

    public ContactPermissionDto actOnContactRequest(UserPrincipal actor, String requestId, String rawAction) {
        ContactSharePermission perm = contactShareStore.findById(requestId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CONTACT_REQUEST_NOT_FOUND", "contact.request.not_found"));

        // STRICT OWNER-ONLY ENFORCEMENT: only the owner of the phone/email can APPROVE, DECLINE, or REVOKE!
        if (!actor.getUserId().equals(perm.getOwnerUserId())) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "auth.forbidden");
        }

        String action = rawAction == null ? "" : rawAction.trim().toUpperCase();
        Instant now = Instant.now();

        switch (action) {
            case "APPROVE" -> {
                perm.setStatus(ContactRequestStatus.APPROVED);
                perm.setRespondedAt(now);
                perm.setRevokedAt(null);
                notificationService.notify(
                        perm.getRequesterUserId(),
                        NotificationType.CONTACT_REQUEST_APPROVED,
                        "Contact Request Approved",
                        "Member " + actor.getProfileCode() + " approved your contact share request.",
                        perm.getId(),
                        actor.getProfileCode()
                );
            }
            case "DECLINE" -> {
                perm.setStatus(ContactRequestStatus.DECLINED);
                perm.setRespondedAt(now);
            }
            case "REVOKE" -> {
                perm.setStatus(ContactRequestStatus.REVOKED);
                perm.setRevokedAt(now);
                notificationService.notify(
                        perm.getRequesterUserId(),
                        NotificationType.CONTACT_REQUEST_REVOKED,
                        "Contact Access Revoked",
                        "Member " + actor.getProfileCode() + " revoked contact sharing access.",
                        perm.getId(),
                        actor.getProfileCode()
                );
            }
            default -> throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_ACTION", "error.bad_request");
        }

        perm = contactShareStore.save(perm);
        return toContactDto(perm, actor.getUserId());
    }

    public List<ContactPermissionDto> listContactRequests(UserPrincipal actor, String direction) {
        String dir = direction == null ? "incoming" : direction.trim().toLowerCase();
        List<ContactSharePermission> perms = switch (dir) {
            case "outgoing" -> contactShareStore.findByRequesterUserId(actor.getUserId());
            case "active_shares" -> contactShareStore.findByOwnerUserId(actor.getUserId()).stream()
                    .filter(p -> p.getStatus() == ContactRequestStatus.APPROVED).toList();
            default -> contactShareStore.findByOwnerUserId(actor.getUserId());
        };
        return perms.stream()
                .sorted(Comparator.comparing(ContactSharePermission::getRequestedAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .map(p -> toContactDto(p, actor.getUserId()))
                .toList();
    }

    // --- Shortlists & Visitors ---

    public void addShortlist(UserPrincipal actor, String targetProfileCode) {
        Profile target = requireProfile(targetProfileCode);
        ShortlistView sv = shortlistViewStore.findByActorAndTarget(actor.getUserId(), target.getUserId())
                .orElseGet(() -> {
                    ShortlistView created = new ShortlistView();
                    created.setActorUserId(actor.getUserId());
                    created.setTargetUserId(target.getUserId());
                    created.setTargetProfileCode(target.getProfileCode());
                    return created;
                });
        sv.setShortlisted(true);
        sv.setShortlistedAt(Instant.now());
        shortlistViewStore.save(sv);
    }

    public void removeShortlist(UserPrincipal actor, String targetProfileCode) {
        Profile target = requireProfile(targetProfileCode);
        shortlistViewStore.findByActorAndTarget(actor.getUserId(), target.getUserId())
                .ifPresent(sv -> {
                    sv.setShortlisted(false);
                    shortlistViewStore.save(sv);
                });
    }

    public List<VisitorDto> getVisitors(UserPrincipal actor) {
        return shortlistViewStore.findVisitorsForTarget(actor.getUserId()).stream()
                .map(sv -> {
                    Profile visitor = profileStore.findByUserId(sv.getActorUserId()).orElse(null);
                    if (visitor == null) return null;
                    return new VisitorDto(
                            visitor.getProfileCode(),
                            visitor.getFullName(),
                            ContactPrivacyMapper.computeAge(visitor.getDateOfBirth()),
                            visitor.getCity(),
                            visitor.getReligion(),
                            visitor.getCommunity(),
                            DiscoveryService.primaryApprovedPhoto(visitor),
                            sv.getLastViewedAt(),
                            sv.getViewCount()
                    );
                })
                .filter(v -> v != null)
                .toList();
    }

    // --- Abuse Reports ---

    public ReportDto createReport(UserPrincipal actor, ReportCreateRequest req) {
        Instant now = Instant.now();
        AbuseReport report = new AbuseReport();
        report.setReporterUserId(actor.getUserId());
        report.setReporterProfileCode(actor.getProfileCode());
        report.setTargetType(req.targetType());
        report.setTargetProfileCode(req.targetProfileCode().trim().toUpperCase());
        report.setTargetId(req.targetId());
        report.setReason(req.reason().trim());
        report.setDescription(req.description());
        report.setStatus(ReportStatus.OPEN);
        report.setCreatedAt(now);
        report.setUpdatedAt(now);
        report = reportStore.save(report);
        return toReportDto(report);
    }

    public static ReportDto toReportDto(AbuseReport r) {
        return new ReportDto(
                r.getId(), r.getReporterProfileCode(), r.getTargetType(),
                r.getTargetId(), r.getTargetProfileCode(), r.getReason(),
                r.getDescription(), r.getStatus(), r.getResolutionNote(),
                r.getHandledByAdminId(), r.getCreatedAt(), r.getUpdatedAt()
        );
    }

    private Profile requireProfile(String profileCode) {
        return profileStore.findByProfileCodeIgnoreCase(profileCode)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "PROFILE_NOT_FOUND", "profile.not_found"));
    }

    private void requireParty(String actorUserId, String expectedUserId) {
        if (!actorUserId.equals(expectedUserId)) {
            throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "auth.forbidden");
        }
    }

    private InterestDto toInterestDto(Interest i, String viewerUserId) {
        boolean outgoing = viewerUserId.equals(i.getSenderUserId());
        String counterpartUserId = outgoing ? i.getReceiverUserId() : i.getSenderUserId();
        Profile cp = profileStore.findByUserId(counterpartUserId).orElse(null);
        return new InterestDto(
                i.getId(),
                outgoing ? "SENT" : "RECEIVED",
                i.getSenderProfileCode(),
                i.getReceiverProfileCode(),
                cp != null ? cp.getFullName() : counterpartUserId,
                cp != null ? ContactPrivacyMapper.computeAge(cp.getDateOfBirth()) : null,
                cp != null ? cp.getCity() : null,
                cp != null ? cp.getReligion() : null,
                cp != null ? cp.getCommunity() : null,
                DiscoveryService.primaryApprovedPhoto(cp),
                i.getStatus(),
                i.getMessage(),
                i.getCreatedAt(),
                i.getUpdatedAt()
        );
    }

    private ContactPermissionDto toContactDto(ContactSharePermission p, String viewerUserId) {
        boolean isOwner = viewerUserId.equals(p.getOwnerUserId());
        String counterpartUserId = isOwner ? p.getRequesterUserId() : p.getOwnerUserId();
        Profile cp = profileStore.findByUserId(counterpartUserId).orElse(null);
        return new ContactPermissionDto(
                p.getId(),
                isOwner ? "INCOMING" : "OUTGOING",
                p.getOwnerProfileCode(),
                p.getRequesterProfileCode(),
                cp != null ? cp.getFullName() : counterpartUserId,
                cp != null ? cp.getCity() : null,
                DiscoveryService.primaryApprovedPhoto(cp),
                p.getStatus(),
                p.getNote(),
                p.getRequestedAt(),
                p.getRespondedAt(),
                p.getRevokedAt()
        );
    }
}
