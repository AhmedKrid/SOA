package com.partysnap.dto;

public class GuestDTO {
    private Long id;
    private String name;
    private Long partyId;

    public GuestDTO() {
    }

    public GuestDTO(Long id, String name, Long partyId) {
        this.id = id;
        this.name = name;
        this.partyId = partyId;
    }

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

    public Long getPartyId() {
        return partyId;
    }

    public void setPartyId(Long partyId) {
        this.partyId = partyId;
    }
}
