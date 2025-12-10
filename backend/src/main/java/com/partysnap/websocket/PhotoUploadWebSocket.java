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
 * WebSocket endpoint for real-time photo upload notifications
 * Notifies all guests when a new photo is uploaded to the party
 */
@ApplicationScoped
@ServerEndpoint("/ws/photos/{partyId}")
public class PhotoUploadWebSocket {

    private static final Logger LOGGER = Logger.getLogger(PhotoUploadWebSocket.class.getName());

    // Store sessions per party
    private static final Map<String, Map<String, Session>> partySessions = new ConcurrentHashMap<>();

    @OnOpen
    public void onOpen(Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("Photo WebSocket opened for party: " + partyId + ", session: " + session.getId());

        partySessions.computeIfAbsent(partyId, k -> new ConcurrentHashMap<>())
                .put(session.getId(), session);

        try {
            session.getBasicRemote().sendText(
                    "{\"type\":\"connected\",\"message\":\"Connected to photo updates for party " + partyId + "\"}");
        } catch (IOException e) {
            LOGGER.severe("Error sending welcome message: " + e.getMessage());
        }
    }

    @OnMessage
    public void onMessage(String message, Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("Photo message received for party " + partyId + ": " + message);

        // Broadcast photo upload notifications to all sessions
        broadcastToParty(partyId, message, null);
    }

    @OnClose
    public void onClose(Session session, @PathParam("partyId") String partyId) {
        LOGGER.info("Photo WebSocket closed for party: " + partyId + ", session: " + session.getId());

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
        LOGGER.severe("Photo WebSocket error for party " + partyId + ": " + throwable.getMessage());
    }

    /**
     * Broadcast message to all sessions in a party
     */
    private void broadcastToParty(String partyId, String message, String excludeSessionId) {
        Map<String, Session> sessions = partySessions.get(partyId);
        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if ((excludeSessionId == null || !sessionId.equals(excludeSessionId)) && session.isOpen()) {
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
     * Notify all guests that a new photo was uploaded
     */
    public static void notifyPhotoUploaded(String partyId, Long photoId, String guestName) {
        String message = String.format(
                "{\"type\":\"photo_uploaded\",\"photoId\":%d,\"guestName\":\"%s\",\"message\":\"New photo uploaded by %s\"}",
                photoId, guestName, guestName);

        Map<String, Session> sessions = partySessions.get(partyId);
        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if (session.isOpen()) {
                    try {
                        session.getBasicRemote().sendText(message);
                    } catch (IOException e) {
                        LOGGER.severe("Error sending photo notification: " + e.getMessage());
                    }
                }
            });
        }
    }

    /**
     * Notify all guests about photo upload progress
     */
    public static void notifyUploadProgress(String partyId, int totalPhotos, int uploadedPhotos) {
        String message = String.format(
                "{\"type\":\"upload_progress\",\"total\":%d,\"uploaded\":%d,\"message\":\"%d of %d photos uploaded\"}",
                totalPhotos, uploadedPhotos, uploadedPhotos, totalPhotos);

        Map<String, Session> sessions = partySessions.get(partyId);
        if (sessions != null) {
            sessions.forEach((sessionId, session) -> {
                if (session.isOpen()) {
                    try {
                        session.getBasicRemote().sendText(message);
                    } catch (IOException e) {
                        LOGGER.severe("Error sending upload progress: " + e.getMessage());
                    }
                }
            });
        }
    }
}
