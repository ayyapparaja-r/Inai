package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.MasterDataItem;
import com.inai.matrimony.repository.MasterDataStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@Profile("mongo")
public class MongoMasterDataStore implements MasterDataStore {
    private final MasterDataMongoRepository repo;
    public MongoMasterDataStore(MasterDataMongoRepository repo) { this.repo = repo; }

    @Override public MasterDataItem save(MasterDataItem item) { return repo.save(item); }
    @Override public Optional<MasterDataItem> findById(String id) { return repo.findById(id); }
    @Override public Optional<MasterDataItem> findByCategoryAndKey(MasterDataCategory c, String key) { return repo.findByCategoryAndKeyIgnoreCase(c, key); }
    @Override public List<MasterDataItem> findByCategory(MasterDataCategory c) { return repo.findByCategoryOrderBySortOrderAscKeyAsc(c); }
    @Override public List<MasterDataItem> findAll() { return repo.findAllByOrderByCategoryAscSortOrderAscKeyAsc(); }
    @Override public void deleteById(String id) { repo.deleteById(id); }
}
