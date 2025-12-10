package com.partysnap.websocket;

import jakarta.websocket.*;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;
import jakarta.enterprise.context.ApplicationScoped;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.logging.Logger;

/**
 * WebSocket endpoint for real-time countdown synchronization
 * Allows all guests to see the same countdown timer
 */
@ApplicationScoped
@ServerEndpoint("/ws/countdown/{partyId}")
public class CountdownWebSocket {

    private static final Logger LOGGER = Logger.getLogger(CountdownWebSocket.class.getName());

    // Store sessions per party
    private static final Map<String, Map<String, Session>> partySessions = new ConcurrentHashMap<>();

    @OnOpen
    public void onOpen(Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("WebSocket opened for party: " + partyId + ", session: " + session.getId());

        partySessions.computeIfAbsent(partyId, k -> new ConcurrentHashMap<>())
                .put(session.getId(), session);

        // Send welcome message
        try {
            session.getBasicRemote().sendText(
                    "{\"type\":\"connected\",\"message\":\"Connected to countdown for party " + partyId + "\"}");
        } catch (IOException e) {
            LOGGER.severe("Error sending welcome message: " + e.getMessage());
        }
    }

    @OnMessage
    public void onMessage(String message, Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("Message received for party " + partyId + ": " + message);

        // Broadcast countdown updates to all sessions in this party
        broadcastToParty(partyId, message, session.getId());
    }

    @OnClose
    public void onClose(Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("WebSocket closed for party: " + partyId + ", session: " + session.getId());

        Map<String, Session> sessions = partySessions.get(partyId);
        if (sessions != null) {
            sessions.remove(session.getId());
            if (sessions.isEmpty()) {
                partySessions.remove(partyId);
            }
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable, @PathParam("partyId") String partyId) {
        LOGGER.severe("WebSocket error for party " + partyId + ": " + throwable.getMessage());
    }

    /**
     * Broadcast message to all sessions in a party
     */
    private void broadcastToParty(String partyId, String message, String excludeSessionId) {
        Map<String, Session> sessions = partySessions.get(partyId);
        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if (!sessionId.equals(excludeSessionId) && session.isOpen()) {
                    try {
                        session.getBasicRemote().sendText(message);
                    } catch (IOException e) {
                        LOGGER.severe("Error broadcasting to session " + sessionId + ": " + e.getMessage());
                    }
                }
            });
        }
    }

    /**
     * Send countdown update to all guests in a party
     */
    public static void sendCountdownUpdate(String partyId, int remainingSeconds) {
        String message = String.format("{\"type\":\"countdown\",\"remaining\":%d}", remainingSeconds);
        Map<String, Session> sessions = partySessions.get(partyId);

        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if (session.isOpen()) {
                    try {
                        session.getBasicRemote().sendText(message);
                    } catch (IOException e) {
                        LOGGER.severe("Error sending countdown update: " + e.getMessage());
                    }
                }
            });
        }
    }

    /**
     * Notify all guests that countdown has finished
     */
    public static void notifyCountdownFinished(String partyId) {
        String message = "{\"type\":\"finished\",\"message\":\"Countdown finished! Time to upload photos!\"}";
        Map<String, Session> sessions = partySessions.get(partyId);

        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if (session.isOpen()) {
                    try {
                        session.getBasicRemote().sendText(message);
                    } catch (IOException e) {
                        LOGGER.severe("Error sending finished notification: " + e.getMessage());
                    }
                }
            });
        }
    }
}
