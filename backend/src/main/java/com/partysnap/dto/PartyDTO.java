package com.partysnap.dto;

import java.time.LocalDateTime;
import java.util.List;

public class PartyDTO {
    private Long id;
    private String name;
    private String hostName;
    private LocalDateTime eventDate;
    private String qrCode;

    // Constructors
    public PartyDTO() {
    }

    public PartyDTO(Long id, String name, String hostName, LocalDateTime eventDate, String qrCode) {
        this.id = id;
        this.name = name;
        this.hostName = hostName;
        this.eventDate = eventDate;
        this.qrCode = qrCode;
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getHostName() {
        return hostName;
    }

    public void setHostName(String hostName) {
        this.hostName = hostName;
    }

    public LocalDateTime getEventDate() {
        return eventDate;
    }

    public void setEventDate(LocalDateTime eventDate) {
        this.eventDate = eventDate;
    }

    public String getQrCode() {
        return qrCode;
    }

    public void setQrCode(String qrCode) {
        this.qrCode = qrCode;
    }
}
