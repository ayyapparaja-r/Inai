package com.inai.matrimony.domain;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.mapping.Document;

import java.util.HashMap;
import java.util.Map;

@Document(collection = "master_data")
@CompoundIndex(name = "idx_master_cat_key", def = "{'category': 1, 'key': 1}", unique = true)
public class MasterDataItem {
    @Id
    private String id;
    private MasterDataCategory category;
    private String key;
    private String parentKey;
    private Map<String, String> labels = new HashMap<>();
    private int sortOrder;
    private boolean active = true;

    public MasterDataItem() {}

    public MasterDataItem(String id, MasterDataCategory category, String key, String parentKey,
                          Map<String, String> labels, int sortOrder, boolean active) {
        this.id = id;
        this.category = category;
        this.key = key;
        this.parentKey = parentKey;
        this.labels = labels != null ? new HashMap<>(labels) : new HashMap<>();
        this.sortOrder = sortOrder;
        this.active = active;
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public MasterDataCategory getCategory() { return category; }
    public void setCategory(MasterDataCategory category) { this.category = category; }

    public String getKey() { return key; }
    public void setKey(String key) { this.key = key; }

    public String getParentKey() { return parentKey; }
    public void setParentKey(String parentKey) { this.parentKey = parentKey; }

    public Map<String, String> getLabels() { return labels; }
    public void setLabels(Map<String, String> labels) { this.labels = labels != null ? labels : new HashMap<>(); }

    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public String getLocalizedLabel(String lang) {
        if (labels == null || labels.isEmpty()) return key;
        String val = labels.get(lang);
        if (val != null && !val.isBlank()) return val;
        String en = labels.get("en");
        return (en != null && !en.isBlank()) ? en : key;
    }
}
