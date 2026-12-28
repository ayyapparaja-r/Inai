package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.ShortlistView;
import com.inai.matrimony.repository.ShortlistViewStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoShortlistViewStore implements ShortlistViewStore {
    private final ShortlistViewMongoRepository repo;
    public MongoShortlistViewStore(ShortlistViewMongoRepository repo) { this.repo = repo; }

    @Override public ShortlistView save(ShortlistView item) { return repo.save(item); }
    @Override public Optional<ShortlistView> findByActorAndTarget(String a, String t) { return repo.findByActorUserIdAndTargetUserId(a, t); }
    @Override public List<ShortlistView> findShortlistedByActor(String actorUserId) { return repo.findByActorUserIdAndShortlistedTrue(actorUserId); }
    @Override public List<ShortlistView> findVisitorsForTarget(String targetUserId) { return repo.findByTargetUserIdAndLastViewedAtNotNullOrderByLastViewedAtDesc(targetUserId); }
}
