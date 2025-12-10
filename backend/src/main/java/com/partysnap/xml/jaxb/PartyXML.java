package com.partysnap.xml.jaxb;

import jakarta.xml.bind.annotation.*;
import java.util.List;

@XmlRootElement(name = "party")
@XmlAccessorType(XmlAccessType.FIELD)
public class PartyXML {

    @XmlAttribute
    private Long id;

    @XmlElement(required = true)
    private String name;

    @XmlElement(name = "host")
    private String hostName;

    @XmlElementWrapper(name = "photos")
    @XmlElement(name = "photo")
    private List<PhotoXML> photos;

    @XmlElementWrapper(name = "guests")
    @XmlElement(name = "guest")
    private List<GuestXML> guests;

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

    public List<PhotoXML> getPhotos() {
        return photos;
    }

    public void setPhotos(List<PhotoXML> photos) {
        this.photos = photos;
    }

    public List<GuestXML> getGuests() {
        return guests;
    }

    public void setGuests(List<GuestXML> guests) {
        this.guests = guests;
    }
}
