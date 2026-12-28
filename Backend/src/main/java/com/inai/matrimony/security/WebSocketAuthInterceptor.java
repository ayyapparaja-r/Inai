package com.inai.matrimony.security;

import com.inai.matrimony.domain.DomainEnums.AccountStatus;
import com.inai.matrimony.domain.User;
import com.inai.matrimony.repository.UserStore;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.stereotype.Component;

import java.util.Optional;

@Component
public class WebSocketAuthInterceptor implements ChannelInterceptor {
    private final JwtService jwtService;
    private final UserStore userStore;

    public WebSocketAuthInterceptor(JwtService jwtService, UserStore userStore) {
        this.jwtService = jwtService;
        this.userStore = userStore;
    }

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
        if (accessor != null && StompCommand.CONNECT.equals(accessor.getCommand())) {
            String authHeader = accessor.getFirstNativeHeader("Authorization");
            if (authHeader != null && authHeader.startsWith("Bearer ")) {
                String token = authHeader.substring(7).trim();
                try {
                    Claims claims = jwtService.parseToken(token);
                    if (jwtService.isTokenType(claims, "access")) {
                        UserPrincipal principal = jwtService.toPrincipal(claims);
                        Optional<User> userOpt = userStore.findById(principal.getUserId());
                        if (userOpt.isPresent() && userOpt.get().getStatus() == AccountStatus.ACTIVE) {
                            User user = userOpt.get();
                            UserPrincipal live = new UserPrincipal(
                                    user.getId(), user.getEmail(), user.getProfileCode(), user.getRole());
                            UsernamePasswordAuthenticationToken auth = new UsernamePasswordAuthenticationToken(
                                    live, null, live.getAuthorities());
                            accessor.setUser(auth);
                        }
                    }
                } catch (JwtException | IllegalArgumentException ignored) {
                    // Unauthenticated STOMP connections are rejected by controllers.
                }
            }
        }
        return message;
    }
}
