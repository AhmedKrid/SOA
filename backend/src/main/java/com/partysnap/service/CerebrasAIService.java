package com.partysnap.service;

import jakarta.enterprise.context.RequestScoped;

@RequestScoped
public class CerebrasAIService {

    public String generateCaption(String imageBase64) {
        // Implement Cerebras API call here
        // HttpClients, etc.
        return "AI Generated Caption for Event";
    }
}
