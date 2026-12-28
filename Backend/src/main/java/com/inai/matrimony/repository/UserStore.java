package com.inai.matrimony.repository;

import com.inai.matrimony.domain.User;

import java.util.List;
import java.util.Optional;

public interface UserStore {
    User save(User user);
    Optional<User> findById(String id);
    Optional<User> findByEmailIgnoreCase(String email);
    Optional<User> findByMobileNumber(String mobileNumber);
    Optional<User> findByProfileCode(String profileCode);
    List<User> findAll();
    boolean existsByEmailIgnoreCase(String email);
    boolean existsByMobileNumber(String mobileNumber);
}
