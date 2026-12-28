package com.inai.matrimony.controller;

import com.inai.matrimony.dto.ApiResponse;
import com.inai.matrimony.dto.ChatDtos.ChatMessageDto;
import com.inai.matrimony.dto.ChatDtos.ConversationDto;
import com.inai.matrimony.dto.ChatDtos.SendMessageRequest;
import com.inai.matrimony.dto.ChatDtos.StompChatMessage;
import com.inai.matrimony.security.SecurityUtils;
import com.inai.matrimony.security.UserPrincipal;
import com.inai.matrimony.service.ChatService;
import jakarta.validation.Valid;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/v1/chat")
public class ChatController {
    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    @GetMapping("/conversations")
    public ApiResponse<List<ConversationDto>> listConversations() {
        return ApiResponse.ok("OK", chatService.listConversations(SecurityUtils.currentPrincipal()));
    }

    @PostMapping("/conversations/{targetProfileCode}")
    public ApiResponse<ConversationDto> startConversation(@PathVariable String targetProfileCode) {
        return ApiResponse.ok("OK", chatService.startOrGetConversation(SecurityUtils.currentPrincipal(), targetProfileCode));
    }

    @GetMapping("/conversations/{conversationId}/messages")
    public ApiResponse<List<ChatMessageDto>> getMessages(@PathVariable String conversationId) {
        return ApiResponse.ok("OK", chatService.getMessages(SecurityUtils.currentPrincipal(), conversationId));
    }

    @PostMapping("/conversations/{conversationId}/messages")
    public ApiResponse<ChatMessageDto> sendMessage(
            @PathVariable String conversationId,
            @Valid @RequestBody SendMessageRequest req) {
        return ApiResponse.ok("Message sent", chatService.sendMessage(SecurityUtils.currentPrincipal(), conversationId, req.content()));
    }

    @PostMapping("/conversations/{conversationId}/block")
    public ApiResponse<ConversationDto> blockConversation(@PathVariable String conversationId) {
        return ApiResponse.ok("Conversation blocked", chatService.blockConversation(SecurityUtils.currentPrincipal(), conversationId));
    }

    @MessageMapping("/chat.send")
    public void handleStompMessage(StompChatMessage payload, Principal principal) {
        UserPrincipal actor = SecurityUtils.fromPrincipal(principal);
        chatService.sendMessage(actor, payload.conversationId(), payload.content());
    }
}
