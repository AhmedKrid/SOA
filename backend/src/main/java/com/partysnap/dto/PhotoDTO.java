package com.partysnap.dto;

import java.time.LocalDateTime;

public class PhotoDTO {
    private Long id;
    private String imageUrl;
    private String base64Content;
    private LocalDateTime capturedAt;
    private Long partyId;
    private Long guestId;

    public PhotoDTO() {
    }

    public PhotoDTO(Long id, String imageUrl, LocalDateTime capturedAt, Long partyId, Long guestId) {
        this.id = id;
        this.imageUrl = imageUrl;
        this.capturedAt = capturedAt;
        this.partyId = partyId;
        this.guestId = guestId;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getBase64Content() {
        return base64Content;
    }

    public void setBase64Content(String base64Content) {
        this.base64Content = base64Content;
    }

    public LocalDateTime getCapturedAt() {
        return capturedAt;
    }

    public void setCapturedAt(LocalDateTime capturedAt) {
        this.capturedAt = capturedAt;
    }

    public Long getPartyId() {
        return partyId;
    }

    public void setPartyId(Long partyId) {
        this.partyId = partyId;
    }

    public Long getGuestId() {
        return guestId;
    }

    public void setGuestId(Long guestId) {
        this.guestId = guestId;
    }
}
