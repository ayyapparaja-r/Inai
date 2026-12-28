package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.repository.ProfileStore;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@org.springframework.context.annotation.Profile("mock")
public class MockProfileStore implements ProfileStore {
    private final ConcurrentHashMap<String, Profile> store = new ConcurrentHashMap<>();

    @Override
    public Profile save(Profile profile) {
        if (profile.getId() == null || profile.getId().isBlank()) {
            profile.setId(UUID.randomUUID().toString());
        }
        store.put(profile.getId(), profile);
        return profile;
    }

    @Override
    public Optional<Profile> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<Profile> findByUserId(String userId) {
        if (userId == null) return Optional.empty();
        return store.values().stream()
                .filter(p -> userId.equals(p.getUserId()))
                .findFirst();
    }

    @Override
    public Optional<Profile> findByProfileCodeIgnoreCase(String profileCode) {
        if (profileCode == null) return Optional.empty();
        return store.values().stream()
                .filter(p -> p.getProfileCode() != null && p.getProfileCode().equalsIgnoreCase(profileCode.trim()))
                .findFirst();
    }

    @Override
    public List<Profile> findAll() {
        return new ArrayList<>(store.values());
    }
}
