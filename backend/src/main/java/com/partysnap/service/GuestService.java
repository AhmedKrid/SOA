package com.partysnap.service;

import com.partysnap.entity.Guest;
import com.partysnap.entity.Party;
import com.partysnap.repository.GuestRepository;
import com.partysnap.repository.PartyRepository;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.transaction.Transactional;
import java.util.List;

@RequestScoped
public class GuestService {

    @Inject
    private GuestRepository guestRepository;

    @Inject
    private PartyRepository partyRepository;

    @Transactional
    public Guest addGuestToParty(Long partyId, Guest guest) {
        Party party = partyRepository.findById(partyId)
                .orElseThrow(() -> new IllegalArgumentException("Party not found"));
        guest.setParty(party);
        guestRepository.save(guest);
        return guest;
    }

    public List<Guest> getGuestsForParty(Long partyId) {
        return guestRepository.findByPartyId(partyId);
    }
}
