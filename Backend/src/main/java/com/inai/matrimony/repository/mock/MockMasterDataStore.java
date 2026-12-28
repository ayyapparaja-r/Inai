package com.inai.matrimony.repository.mock;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.MasterDataItem;
import com.inai.matrimony.repository.MasterDataStore;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Repository;

import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Repository
@Profile("mock")
public class MockMasterDataStore implements MasterDataStore {
    private final ConcurrentHashMap<String, MasterDataItem> store = new ConcurrentHashMap<>();

    @Override
    public MasterDataItem save(MasterDataItem item) {
        if (item.getId() == null || item.getId().isBlank()) {
            item.setId(UUID.randomUUID().toString());
        }
        store.put(item.getId(), item);
        return item;
    }

    @Override
    public Optional<MasterDataItem> findById(String id) {
        return Optional.ofNullable(id == null ? null : store.get(id));
    }

    @Override
    public Optional<MasterDataItem> findByCategoryAndKey(MasterDataCategory category, String key) {
        return store.values().stream()
                .filter(i -> i.getCategory() == category && i.getKey() != null && i.getKey().equalsIgnoreCase(key))
                .findFirst();
    }

    @Override
    public List<MasterDataItem> findByCategory(MasterDataCategory category) {
        return store.values().stream()
                .filter(i -> i.getCategory() == category)
                .sorted(Comparator.comparingInt(MasterDataItem::getSortOrder).thenComparing(MasterDataItem::getKey))
                .toList();
    }

    @Override
    public List<MasterDataItem> findAll() {
        return store.values().stream()
                .sorted(Comparator.comparing(MasterDataItem::getCategory)
                        .thenComparingInt(MasterDataItem::getSortOrder)
                        .thenComparing(MasterDataItem::getKey))
                .toList();
    }

    @Override
    public void deleteById(String id) {
        if (id != null) store.remove(id);
    }
}
