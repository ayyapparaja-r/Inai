package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.User;
import com.inai.matrimony.repository.UserStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockUserStore implements UserStore {
    private final ConcurrentHashMap<String, User> store = new ConcurrentHashMap<>();

    @Override
    public User save(User user) {
        if (user.getId() == null || user.getId().isBlank()) {
            user.setId(UUID.randomUUID().toString());
        }
        store.put(user.getId(), user);
        return user;
    }

    @Override
    public Optional<User> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<User> findByEmailIgnoreCase(String email) {
        if (email == null) return Optional.empty();
        return store.values().stream()
                .filter(u -> u.getEmail() != null && u.getEmail().equalsIgnoreCase(email.trim()))
                .findFirst();
    }

    @Override
    public Optional<User> findByMobileNumber(String mobileNumber) {
        if (mobileNumber == null) return Optional.empty();
        String norm = mobileNumber.trim();
        return store.values().stream()
                .filter(u -> norm.equals(u.getMobileNumber()))
                .findFirst();
    }

    @Override
    public Optional<User> findByProfileCode(String profileCode) {
        if (profileCode == null) return Optional.empty();
        return store.values().stream()
                .filter(u -> u.getProfileCode() != null && u.getProfileCode().equalsIgnoreCase(profileCode.trim()))
                .findFirst();
    }

    @Override
    public List<User> findAll() {
        return new ArrayList<>(store.values());
    }

    @Override
    public boolean existsByEmailIgnoreCase(String email) {
        return findByEmailIgnoreCase(email).isPresent();
    }

    @Override
    public boolean existsByMobileNumber(String mobileNumber) {
        return findByMobileNumber(mobileNumber).isPresent();
    }
}
