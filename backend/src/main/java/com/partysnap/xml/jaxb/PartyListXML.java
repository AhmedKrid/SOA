package com.partysnap.xml.jaxb;

import jakarta.xml.bind.annotation.*;
import java.util.List;

@XmlRootElement(name = "parties")
@XmlAccessorType(XmlAccessType.FIELD)
public class PartyListXML {

    @XmlElement(name = "party")
    private List<PartyXML> parties;

    public List<PartyXML> getParties() {
        return parties;
    }

    public void setParties(List<PartyXML> parties) {
        this.parties = parties;
    }
}
