package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Interest;
import com.inai.matrimony.repository.InterestStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoInterestStore implements InterestStore {
    private final InterestMongoRepository repo;
    public MongoInterestStore(InterestMongoRepository repo) { this.repo = repo; }

    @Override public Interest save(Interest interest) { return repo.save(interest); }
    @Override public Optional<Interest> findById(String id) { return repo.findById(id); }
    @Override public Optional<Interest> findBySenderAndReceiver(String s, String r) { return repo.findBySenderUserIdAndReceiverUserId(s, r); }
    @Override public List<Interest> findBySenderUserId(String senderUserId) { return repo.findBySenderUserId(senderUserId); }
    @Override public List<Interest> findByReceiverUserId(String receiverUserId) { return repo.findByReceiverUserId(receiverUserId); }
    @Override public List<Interest> findAll() { return repo.findAll(); }
}
