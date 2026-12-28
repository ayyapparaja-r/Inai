package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.Interest;
import com.inai.matrimony.repository.InterestStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockInterestStore implements InterestStore {
    private final ConcurrentHashMap<String, Interest> store = new ConcurrentHashMap<>();

    @Override
    public Interest save(Interest interest) {
        if (interest.getId() == null || interest.getId().isBlank()) {
            interest.setId(UUID.randomUUID().toString());
        }
        store.put(interest.getId(), interest);
        return interest;
    }

    @Override
    public Optional<Interest> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<Interest> findBySenderAndReceiver(String senderUserId, String receiverUserId) {
        return store.values().stream()
                .filter(i -> senderUserId.equals(i.getSenderUserId()) && receiverUserId.equals(i.getReceiverUserId()))
                .findFirst();
    }

    @Override
    public List<Interest> findBySenderUserId(String senderUserId) {
        return store.values().stream()
                .filter(i -> senderUserId.equals(i.getSenderUserId()))
                .toList();
    }

    @Override
    public List<Interest> findByReceiverUserId(String receiverUserId) {
        return store.values().stream()
                .filter(i -> receiverUserId.equals(i.getReceiverUserId()))
                .toList();
    }

    @Override
    public List<Interest> findAll() {
        return new ArrayList<>(store.values());
    }
}
