package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.ContactSharePermission;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface ContactShareMongoRepository extends MongoRepository<ContactSharePermission, String> {
    Optional<ContactSharePermission> findByOwnerUserIdAndRequesterUserId(String ownerUserId, String requesterUserId);
    List<ContactSharePermission> findByOwnerUserId(String ownerUserId);
    List<ContactSharePermission> findByRequesterUserId(String requesterUserId);
}
