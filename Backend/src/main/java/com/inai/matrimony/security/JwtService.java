package com.inai.matrimony.security;

import com.inai.matrimony.config.AppProperties;
import com.inai.matrimony.domain.DomainEnums.Role;
import com.inai.matrimony.domain.User;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Service
public class JwtService {
    private final SecretKey signingKey;
    private final long accessExpiryMs;
    private final long refreshExpiryMs;

    public JwtService(AppProperties properties) {
        String raw = properties.getJwt().getSecret();
        byte[] keyBytes;
        if (raw == null || raw.isBlank()) {
            raw = "SW5haU1hdHJpbW9ueURldk9ubHlTZWNyZXRLZXkyMDI2Rm9ySldUU2lnbmluZ01pbjI1NkJpdHM=";
        }
        try {
            byte[] decoded = Decoders.BASE64.decode(raw);
            keyBytes = decoded.length >= 32 ? decoded : raw.getBytes(StandardCharsets.UTF_8);
        } catch (IllegalArgumentException ex) {
            keyBytes = raw.getBytes(StandardCharsets.UTF_8);
        }
        if (keyBytes.length < 32) {
            byte[] padded = new byte[32];
            System.arraycopy(keyBytes, 0, padded, 0, keyBytes.length);
            keyBytes = padded;
        }
        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
        this.accessExpiryMs = properties.getJwt().getAccessExpiryMs();
        this.refreshExpiryMs = properties.getJwt().getRefreshExpiryMs();
    }

    public String generateAccessToken(User user) {
        return buildToken(user, "access", accessExpiryMs);
    }

    public String generateRefreshToken(User user) {
        return buildToken(user, "refresh", refreshExpiryMs);
    }

    private String buildToken(User user, String tokenType, long expiryMs) {
        long now = System.currentTimeMillis();
        return Jwts.builder()
                .subject(user.getId())
                .claim("email", user.getEmail())
                .claim("profileCode", user.getProfileCode())
                .claim("role", user.getRole().name())
                .claim("type", tokenType)
                .issuedAt(new Date(now))
                .expiration(new Date(now + expiryMs))
                .signWith(signingKey)
                .compact();
    }

    public Claims parseToken(String token) throws JwtException {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public boolean isTokenType(Claims claims, String expectedType) {
        return expectedType.equals(claims.get("type", String.class));
    }

    public UserPrincipal toPrincipal(Claims claims) {
        String userId = claims.getSubject();
        String email = claims.get("email", String.class);
        String profileCode = claims.get("profileCode", String.class);
        String roleStr = claims.get("role", String.class);
        Role role = roleStr != null ? Role.valueOf(roleStr) : Role.USER;
        return new UserPrincipal(userId, email, profileCode, role);
    }
}
