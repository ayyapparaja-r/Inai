package com.inai.matrimony.repository;

import com.inai.matrimony.domain.Profile;

import java.util.List;
import java.util.Optional;

public interface ProfileStore {
    Profile save(Profile profile);
    Optional<Profile> findById(String id);
    Optional<Profile> findByUserId(String userId);
    Optional<Profile> findByProfileCodeIgnoreCase(String profileCode);
    List<Profile> findAll();
}
