package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.Profile;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.Optional;

public interface ProfileMongoRepository extends MongoRepository<Profile, String> {
    Optional<Profile> findByUserId(String userId);
    Optional<Profile> findByProfileCodeIgnoreCase(String profileCode);
}
