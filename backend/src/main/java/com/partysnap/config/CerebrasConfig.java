package com.partysnap.config;

import jakarta.enterprise.context.ApplicationScoped;
import java.util.logging.Logger;

/**
 * Configuration for Cerebras AI Service
 * Manages API keys and endpoints for AI-powered caption generation
 */
@ApplicationScoped
public class CerebrasConfig {

    private static final Logger LOGGER = Logger.getLogger(CerebrasConfig.class.getName());

    // Configuration properties
    private static final String API_ENDPOINT = "https://api.cerebras.ai/v1/chat/completions";
    private static final String MODEL_NAME = "llama3.1-8b";
    private static final int MAX_TOKENS = 100;
    private static final double TEMPERATURE = 0.7;

    /**
     * Get the Cerebras API endpoint
     */
    public String getApiEndpoint() {
        return API_ENDPOINT;
    }

    /**
     * Get the API key from environment variable
     * In production, this should be stored securely (e.g., in environment variables
     * or secrets manager)
     */
    public String getApiKey() {
        String apiKey = System.getenv("CEREBRAS_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            LOGGER.warning("CEREBRAS_API_KEY environment variable not set. AI features may not work.");
            return "";
        }
        return apiKey;
    }

    /**
     * Get the model name to use
     */
    public String getModelName() {
        return MODEL_NAME;
    }

    /**
     * Get the maximum number of tokens for responses
     */
    public int getMaxTokens() {
        return MAX_TOKENS;
    }

    /**
     * Get the temperature setting for AI responses
     * Higher values (e.g., 0.8) make output more random
     * Lower values (e.g., 0.2) make it more focused and deterministic
     */
    public double getTemperature() {
        return TEMPERATURE;
    }

    /**
     * Check if the API is properly configured
     */
    public boolean isConfigured() {
        String apiKey = getApiKey();
        return apiKey != null && !apiKey.isEmpty();
    }

    /**
     * Get connection timeout in milliseconds
     */
    public int getConnectionTimeout() {
        return 10000; // 10 seconds
    }

    /**
     * Get read timeout in milliseconds
     */
    public int getReadTimeout() {
        return 30000; // 30 seconds
    }
}
