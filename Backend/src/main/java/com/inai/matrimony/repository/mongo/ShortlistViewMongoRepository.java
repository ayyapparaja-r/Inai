package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.ShortlistView;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface ShortlistViewMongoRepository extends MongoRepository<ShortlistView, String> {
    Optional<ShortlistView> findByActorUserIdAndTargetUserId(String actorUserId, String targetUserId);
    List<ShortlistView> findByActorUserIdAndShortlistedTrue(String actorUserId);
    List<ShortlistView> findByTargetUserIdAndLastViewedAtNotNullOrderByLastViewedAtDesc(String targetUserId);
}
