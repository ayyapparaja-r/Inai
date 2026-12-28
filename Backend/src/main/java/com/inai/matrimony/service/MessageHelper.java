package com.inai.matrimony.service;

import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Component;

import java.util.Locale;

@Component
public class MessageHelper {
    private final MessageSource messageSource;

    public MessageHelper(MessageSource messageSource) {
        this.messageSource = messageSource;
    }

    public String get(String key) {
        return get(key, null, LocaleContextHolder.getLocale());
    }

    public String get(String key, Object[] args) {
        return get(key, args, LocaleContextHolder.getLocale());
    }

    public String get(String key, Locale locale) {
        return get(key, null, locale);
    }

    public String get(String key, Object[] args, Locale locale) {
        Locale effective = locale != null ? locale : Locale.ENGLISH;
        return messageSource.getMessage(key, args, key, effective);
    }
}
