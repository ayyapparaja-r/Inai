package com.inai.matrimony.repository;

import com.inai.matrimony.domain.ContactSharePermission;

import java.util.List;
import java.util.Optional;

public interface ContactShareStore {
    ContactSharePermission save(ContactSharePermission permission);
    Optional<ContactSharePermission> findById(String id);
    Optional<ContactSharePermission> findByOwnerAndRequester(String ownerUserId, String requesterUserId);
    List<ContactSharePermission> findByOwnerUserId(String ownerUserId);
    List<ContactSharePermission> findByRequesterUserId(String requesterUserId);
    List<ContactSharePermission> findAll();
}
