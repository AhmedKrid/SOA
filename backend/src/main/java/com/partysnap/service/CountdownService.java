package com.partysnap.service;

import com.partysnap.websocket.CountdownWebSocket;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import jakarta.ejb.Singleton;
import jakarta.ejb.Startup;
import java.util.Map;
import java.util.concurrent.*;
import java.util.logging.Logger;

/**
 * Singleton EJB service for managing party countdowns
 * Handles countdown timers for multiple parties simultaneously
 */
@Singleton
@Startup
public class CountdownService {

    private static final Logger LOGGER = Logger.getLogger(CountdownService.class.getName());

    private final Map<Long, CountdownTask> activeCountdowns = new ConcurrentHashMap<>();
    private ScheduledExecutorService scheduler;

    @PostConstruct
    public void init() {
        scheduler = Executors.newScheduledThreadPool(5);
        LOGGER.info("CountdownService initialized");
    }

    @PreDestroy
    public void destroy() {
        if (scheduler != null && !scheduler.isShutdown()) {
            scheduler.shutdownNow();
        }
        LOGGER.info("CountdownService destroyed");
    }

    /**
     * Start a countdown for a party
     * 
     * @param partyId         The party ID
     * @param durationSeconds Duration in seconds
     */
    public void startCountdown(Long partyId, int durationSeconds) {
        // Cancel existing countdown if any
        stopCountdown(partyId);

        CountdownTask task = new CountdownTask(partyId, durationSeconds);
        activeCountdowns.put(partyId, task);

        // Schedule countdown updates every second
        ScheduledFuture<?> future = scheduler.scheduleAtFixedRate(
                task,
                0,
                1,
                TimeUnit.SECONDS);

        task.setFuture(future);

        LOGGER.info("Started countdown for party " + partyId + " with duration " + durationSeconds + " seconds");
    }

    /**
     * Stop a countdown for a party
     * 
     * @param partyId The party ID
     */
    public void stopCountdown(Long partyId) {
        CountdownTask task = activeCountdowns.remove(partyId);
        if (task != null) {
            task.cancel();
            LOGGER.info("Stopped countdown for party " + partyId);
        }
    }

    /**
     * Get remaining time for a party's countdown
     * 
     * @param partyId The party ID
     * @return Remaining seconds, or -1 if no active countdown
     */
    public int getRemainingTime(Long partyId) {
        CountdownTask task = activeCountdowns.get(partyId);
        return task != null ? task.getRemainingSeconds() : -1;
    }

    /**
     * Check if a countdown is active for a party
     * 
     * @param partyId The party ID
     * @return true if countdown is active
     */
    public boolean isCountdownActive(Long partyId) {
        return activeCountdowns.containsKey(partyId);
    }

    /**
     * Inner class representing a countdown task
     */
    private class CountdownTask implements Runnable {
        private final Long partyId;
        private int remainingSeconds;
        private ScheduledFuture<?> future;

        public CountdownTask(Long partyId, int durationSeconds) {
            this.partyId = partyId;
            this.remainingSeconds = durationSeconds;
        }

        public void setFuture(ScheduledFuture<?> future) {
            this.future = future;
        }

        public int getRemainingSeconds() {
            return remainingSeconds;
        }

        public void cancel() {
            if (future != null && !future.isCancelled()) {
                future.cancel(false);
            }
        }

        @Override
        public void run() {
            try {
                if (remainingSeconds > 0) {
                    // Send update via WebSocket
                    CountdownWebSocket.sendCountdownUpdate(partyId.toString(), remainingSeconds);
                    LOGGER.fine("Countdown for party " + partyId + ": " + remainingSeconds + " seconds remaining");
                    remainingSeconds--;
                } else {
                    // Countdown finished
                    CountdownWebSocket.notifyCountdownFinished(partyId.toString());
                    LOGGER.info("Countdown finished for party " + partyId);

                    // Remove from active countdowns
                    activeCountdowns.remove(partyId);
                    cancel();
                }
            } catch (Exception e) {
                LOGGER.severe("Error in countdown task for party " + partyId + ": " + e.getMessage());
            }
        }
    }
}
