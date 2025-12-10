package com.partysnap.dto;

import java.time.LocalDateTime;

public class PartyStoryDTO {
    private Long id;
    private Long partyId;
    private String partyName;
    private String title;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Constructors
    public PartyStoryDTO() {
    }

    public PartyStoryDTO(Long id, Long partyId, String partyName, String title,
            LocalDateTime createdAt, LocalDateTime updatedAt) {
        this.id = id;
        this.partyId = partyId;
        this.partyName = partyName;
        this.title = title;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getPartyId() {
        return partyId;
    }

    public void setPartyId(Long partyId) {
        this.partyId = partyId;
    }

    public String getPartyName() {
        return partyName;
    }

    public void setPartyName(String partyName) {
        this.partyName = partyName;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}
