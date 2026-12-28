package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Profile;
import com.inai.matrimony.repository.ProfileStore;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@org.springframework.context.annotation.Profile("mongo")
public class MongoProfileStore implements ProfileStore {
    private final ProfileMongoRepository repo;
    public MongoProfileStore(ProfileMongoRepository repo) { this.repo = repo; }

    @Override public Profile save(Profile profile) { return repo.save(profile); }
    @Override public Optional<Profile> findById(String id) { return repo.findById(id); }
    @Override public Optional<Profile> findByUserId(String userId) { return repo.findByUserId(userId); }
    @Override public Optional<Profile> findByProfileCodeIgnoreCase(String profileCode) { return repo.findByProfileCodeIgnoreCase(profileCode); }
    @Override public List<Profile> findAll() { return repo.findAll(); }
}
