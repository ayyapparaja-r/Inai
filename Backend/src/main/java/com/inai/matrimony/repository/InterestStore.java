package com.inai.matrimony.repository;

import com.inai.matrimony.domain.Interest;

import java.util.List;
import java.util.Optional;

public interface InterestStore {
    Interest save(Interest interest);
    Optional<Interest> findById(String id);
    Optional<Interest> findBySenderAndReceiver(String senderUserId, String receiverUserId);
    List<Interest> findBySenderUserId(String senderUserId);
    List<Interest> findByReceiverUserId(String receiverUserId);
    List<Interest> findAll();
}
