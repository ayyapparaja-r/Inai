package com.inai.matrimony.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.repository.UserStore;
import com.inai.matrimony.service.MessageHelper;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.LocaleResolver;

import java.io.IOException;
import java.util.Locale;
import java.util.Optional;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    private final JwtService jwtService;
    private final UserStore userStore;
    private final ObjectMapper objectMapper;
    private final MessageHelper messageHelper;
    private final LocaleResolver localeResolver;

    public JwtAuthenticationFilter(JwtService jwtService,
                                   UserStore userStore,
                                   ObjectMapper objectMapper,
                                   MessageHelper messageHelper,
                                   LocaleResolver localeResolver) {
        this.jwtService = jwtService;
        this.userStore = userStore;
        this.objectMapper = objectMapper;
        this.messageHelper = messageHelper;
        this.localeResolver = localeResolver;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        String token = header.substring(7).trim();
        try {
            Claims claims = jwtService.parseToken(token);
            if (!jwtService.isTokenType(claims, "access")) {
                filterChain.doFilter(request, response);
                return;
            }
            UserPrincipal principal = jwtService.toPrincipal(claims);
            Optional<User> userOpt = userStore.findById(principal.getUserId());
            if (userOpt.isEmpty()) {
                filterChain.doFilter(request, response);
                return;
            }
            User user = userOpt.get();
            if (user.getStatus() != AccountStatus.ACTIVE) {
                Locale locale = localeResolver.resolveLocale(request);
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType(MediaType.APPLICATION_JSON_VALUE);
                response.setCharacterEncoding("UTF-8");
                ApiResponse<Void> body = ApiResponse.fail(
                        "ACCOUNT_SUSPENDED",
                        messageHelper.get("auth.account.suspended", locale));
                objectMapper.writeValue(response.getWriter(), body);
                return;
            }

            UserPrincipal livePrincipal = new UserPrincipal(
                    user.getId(), user.getEmail(), user.getProfileCode(), user.getRole());
            UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                    livePrincipal, null, livePrincipal.getAuthorities());
            auth.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
            SecurityContextHolder.getContext().setAuthentication(auth);
        } catch (JwtException | IllegalArgumentException ex) {
            SecurityContextHolder.clearContext();
        }

        filterChain.doFilter(request, response);
    }
}
