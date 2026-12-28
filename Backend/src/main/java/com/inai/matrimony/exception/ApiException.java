package com.inai.matrimony.exception;

import org.springframework.http.HttpStatus;

public class ApiException extends RuntimeException {
    private final HttpStatus status;
    private final String code;
    private final String messageKey;
    private final Object[] args;
    private final Object data;

    public ApiException(HttpStatus status, String code, String messageKey) {
        this(status, code, messageKey, null, null);
    }

    public ApiException(HttpStatus status, String code, String messageKey, Object data) {
        this(status, code, messageKey, null, data);
    }

    public ApiException(HttpStatus status, String code, String messageKey, Object[] args, Object data) {
        super(code);
        this.status = status;
        this.code = code;
        this.messageKey = messageKey;
        this.args = args;
        this.data = data;
    }

    public HttpStatus getStatus() { return status; }
    public String getCode() { return code; }
    public String getMessageKey() { return messageKey; }
    public Object[] getArgs() { return args; }
    public Object getData() { return data; }
}
