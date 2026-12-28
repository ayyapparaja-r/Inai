package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.User;
import com.inai.matrimony.repository.UserStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoUserStore implements UserStore {
    private final UserMongoRepository repo;
    public MongoUserStore(UserMongoRepository repo) { this.repo = repo; }

    @Override public User save(User user) { return repo.save(user); }
    @Override public Optional<User> findById(String id) { return repo.findById(id); }
    @Override public Optional<User> findByEmailIgnoreCase(String email) { return repo.findByEmailIgnoreCase(email); }
    @Override public Optional<User> findByMobileNumber(String mobileNumber) { return repo.findByMobileNumber(mobileNumber); }
    @Override public Optional<User> findByProfileCode(String profileCode) { return repo.findByProfileCodeIgnoreCase(profileCode); }
    @Override public List<User> findAll() { return repo.findAll(); }
    @Override public boolean existsByEmailIgnoreCase(String email) { return repo.existsByEmailIgnoreCase(email); }
    @Override public boolean existsByMobileNumber(String mobileNumber) { return repo.existsByMobileNumber(mobileNumber); }
}
