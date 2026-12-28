package com.inai.matrimony.repository;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.MasterDataItem;

import java.util.List;
import java.util.Optional;

public interface MasterDataStore {
    MasterDataItem save(MasterDataItem item);
    Optional<MasterDataItem> findById(String id);
    Optional<MasterDataItem> findByCategoryAndKey(MasterDataCategory category, String key);
    List<MasterDataItem> findByCategory(MasterDataCategory category);
    List<MasterDataItem> findAll();
    void deleteById(String id);
}
