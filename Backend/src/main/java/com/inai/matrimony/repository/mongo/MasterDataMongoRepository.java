package com.inai.matrimony.repository.mongo;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.MasterDataItem;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;
import java.util.Optional;

public interface MasterDataMongoRepository extends MongoRepository<MasterDataItem, String> {
    Optional<MasterDataItem> findByCategoryAndKeyIgnoreCase(MasterDataCategory category, String key);
    List<MasterDataItem> findByCategoryOrderBySortOrderAscKeyAsc(MasterDataCategory category);
    List<MasterDataItem> findAllByOrderByCategoryAscSortOrderAscKeyAsc();
}
