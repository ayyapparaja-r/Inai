package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.ContactSharePermission;
import com.inai.matrimony.repository.ContactShareStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockContactShareStore implements ContactShareStore {
    private final ConcurrentHashMap<String, ContactSharePermission> store = new ConcurrentHashMap<>();

    @Override
    public ContactSharePermission save(ContactSharePermission permission) {
        if (permission.getId() == null || permission.getId().isBlank()) {
            permission.setId(UUID.randomUUID().toString());
        }
        store.put(permission.getId(), permission);
        return permission;
    }

    @Override
    public Optional<ContactSharePermission> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<ContactSharePermission> findByOwnerAndRequester(String ownerUserId, String requesterUserId) {
        return store.values().stream()
                .filter(p -> ownerUserId.equals(p.getOwnerUserId()) && requesterUserId.equals(p.getRequesterUserId()))
                .findFirst();
    }

    @Override
    public List<ContactSharePermission> findByOwnerUserId(String ownerUserId) {
        return store.values().stream()
                .filter(p -> ownerUserId.equals(p.getOwnerUserId()))
                .toList();
    }

    @Override
    public List<ContactSharePermission> findByRequesterUserId(String requesterUserId) {
        return store.values().stream()
                .filter(p -> requesterUserId.equals(p.getRequesterUserId()))
                .toList();
    }

    @Override
    public List<ContactSharePermission> findAll() {
        return new ArrayList<>(store.values());
    }
}
