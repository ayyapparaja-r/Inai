package com.inai.matrimony.domain;

import com.fasterxml.jackson.annotation.JsonAlias;

public final class DomainEnums {
    private DomainEnums() {}

    public enum Role {
        USER,
        SUPER_ADMIN,
        MODERATOR,
        SUPPORT_AGENT
    }

    public enum AccountStatus {
        ACTIVE,
        SUSPENDED,
        DELETED
    }

    public enum OtpChannel {
        @JsonAlias("SMS")
        MOBILE,
        EMAIL
    }

    public enum Gender {
        MALE,
        FEMALE
    }

    public enum MaritalStatus {
        NEVER_MARRIED,
        DIVORCED,
        WIDOWED,
        AWAITING_DIVORCE
    }

    public enum ModerationStatus {
        PENDING,
        APPROVED,
        REJECTED
    }

    public enum InterestStatus {
        PENDING,
        ACCEPTED,
        DECLINED,
        WITHDRAWN
    }

    public enum ContactRequestStatus {
        PENDING,
        APPROVED,
        DECLINED,
        REVOKED
    }

    public enum ReportStatus {
        OPEN,
        REVIEWED,
        ACTIONED,
        DISMISSED
    }

    public enum ReportTargetType {
        PROFILE,
        PHOTO,
        MESSAGE
    }

    public enum MessageType {
        TEXT,
        SYSTEM
    }

    public enum MasterDataCategory {
        RELIGION,
        COMMUNITY,
        MOTHER_TONGUE,
        CITY,
        EDUCATION,
        RASI,
        NAKSHATRA,
        SUPPORTED_LANGUAGE
    }

    public enum NotificationType {
        INTEREST_RECEIVED,
        INTEREST_ACCEPTED,
        CONTACT_REQUEST_RECEIVED,
        CONTACT_REQUEST_APPROVED,
        CONTACT_REQUEST_REVOKED,
        NEW_MESSAGE,
        PROFILE_VIEWED,
        PHOTO_MODERATED,
        SYSTEM
    }
}
