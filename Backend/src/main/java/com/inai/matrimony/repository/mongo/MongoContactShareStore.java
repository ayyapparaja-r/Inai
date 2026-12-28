package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.ContactSharePermission;
import com.inai.matrimony.repository.ContactShareStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoContactShareStore implements ContactShareStore {
    private final ContactShareMongoRepository repo;
    public MongoContactShareStore(ContactShareMongoRepository repo) { this.repo = repo; }

    @Override public ContactSharePermission save(ContactSharePermission p) { return repo.save(p); }
    @Override public Optional<ContactSharePermission> findById(String id) { return repo.findById(id); }
    @Override public Optional<ContactSharePermission> findByOwnerAndRequester(String o, String r) { return repo.findByOwnerUserIdAndRequesterUserId(o, r); }
    @Override public List<ContactSharePermission> findByOwnerUserId(String ownerUserId) { return repo.findByOwnerUserId(ownerUserId); }
    @Override public List<ContactSharePermission> findByRequesterUserId(String requesterUserId) { return repo.findByRequesterUserId(requesterUserId); }
    @Override public List<ContactSharePermission> findAll() { return repo.findAll(); }
}
