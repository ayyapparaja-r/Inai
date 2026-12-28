package com.inai.matrimony.service;

import com.inai.matrimony.domain.DomainEnums.MasterDataCategory;
import com.inai.matrimony.domain.MasterDataItem;
import com.inai.matrimony.dto.AdminDtos.MasterDataDto;
import com.inai.matrimony.repository.MasterDataStore;
import org.springframework.stereotype.Service;

import java.util.EnumMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class MasterDataService {
    private final MasterDataStore masterDataStore;

    public MasterDataService(MasterDataStore masterDataStore) {
        this.masterDataStore = masterDataStore;
    }

    public Map<MasterDataCategory, List<MasterDataDto>> getGroupedActive(Locale locale, String parentKey) {
        String lang = resolveLang(locale);
        Map<MasterDataCategory, List<MasterDataDto>> result = new EnumMap<>(MasterDataCategory.class);
        for (MasterDataCategory category : MasterDataCategory.values()) {
            List<MasterDataDto> items = masterDataStore.findByCategory(category).stream()
                    .filter(MasterDataItem::isActive)
                    .filter(i -> parentKey == null || parentKey.isBlank()
                            || i.getParentKey() == null || i.getParentKey().equalsIgnoreCase(parentKey))
                    .map(i -> toDto(i, lang))
                    .toList();
            result.put(category, items);
        }
        return result;
    }

    public List<MasterDataDto> getByCategory(MasterDataCategory category, String parentKey, Locale locale) {
        String lang = resolveLang(locale);
        return masterDataStore.findByCategory(category).stream()
                .filter(MasterDataItem::isActive)
                .filter(i -> parentKey == null || parentKey.isBlank()
                        || parentKey.equalsIgnoreCase(i.getParentKey()))
                .map(i -> toDto(i, lang))
                .toList();
    }

    public MasterDataDto toDto(MasterDataItem item, String lang) {
        return new MasterDataDto(
                item.getId(),
                item.getCategory(),
                item.getKey(),
                item.getParentKey(),
                item.getLocalizedLabel(lang),
                item.getLabels(),
                item.getSortOrder(),
                item.isActive()
        );
    }

    public String resolveLang(Locale locale) {
        if (locale == null || locale.getLanguage() == null) return "en";
        String code = locale.getLanguage().toLowerCase();
        return switch (code) {
            case "ta", "te", "ml", "kn", "hi" -> code;
            default -> "en";
        };
    }
}
