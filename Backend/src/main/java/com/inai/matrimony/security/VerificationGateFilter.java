package com.inai.matrimony.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.inai.matrimony.domain.DomainEnums.Role;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.service.MessageHelper;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.LocaleResolver;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

@Component
public class VerificationGateFilter extends OncePerRequestFilter {
    private static final List<String> GATED_PREFIXES = List.of(
            "/api/v1/profiles",
            "/api/v1/matches",
            "/api/v1/search",
            "/api/v1/compatibility",
            "/api/v1/interests",
            "/api/v1/contact-requests",
            "/api/v1/chat",
            "/api/v1/shortlists",
            "/api/v1/profile-visitors",
            "/api/v1/notifications",
            "/api/v1/reports"
    );

    private final UserStore userStore;
    private final ObjectMapper objectMapper;
    private final MessageHelper messageHelper;
    private final LocaleResolver localeResolver;

    public VerificationGateFilter(UserStore userStore,
                                  ObjectMapper objectMapper,
                                  MessageHelper messageHelper,
                                  LocaleResolver localeResolver) {
        this.userStore = userStore;
        this.objectMapper = objectMapper;
        this.messageHelper = messageHelper;
        this.localeResolver = localeResolver;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI();
        if (path == null) return true;
        return GATED_PREFIXES.stream().noneMatch(prefix -> path.equals(prefix) || path.startsWith(prefix + "/"));
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !(auth.getPrincipal() instanceof UserPrincipal principal)) {
            filterChain.doFilter(request, response);
            return;
        }
        if (principal.getRole() != Role.USER) {
            filterChain.doFilter(request, response);
            return;
        }

        Optional<User> userOpt = userStore.findById(principal.getUserId());
        if (userOpt.isEmpty()) {
            filterChain.doFilter(request, response);
            return;
        }

        User user = userOpt.get();
        if (!user.isMobileVerified() || !user.isEmailVerified()) {
            Locale locale = localeResolver.resolveLocale(request);
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("mobileVerified", user.isMobileVerified());
            data.put("emailVerified", user.isEmailVerified());
            data.put("canAccessProfiles", false);

            ApiResponse<Map<String, Object>> payload = ApiResponse.fail(
                    "VERIFICATION_REQUIRED",
                    messageHelper.get("verification.required", locale),
                    data
            );

            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
            response.setCharacterEncoding("UTF-8");
            objectMapper.writeValue(response.getWriter(), payload);
            return;
        }

        filterChain.doFilter(request, response);
    }
}
