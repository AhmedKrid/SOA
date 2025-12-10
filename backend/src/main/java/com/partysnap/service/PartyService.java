package com.partysnap.service;

import com.partysnap.entity.Party;
import com.partysnap.repository.PartyRepository;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.transaction.Transactional;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@RequestScoped
public class PartyService {

    @Inject
    private PartyRepository partyRepository;

    @Transactional
    public Party createParty(Party party) {
        if (party.getEventDate() == null) {
            party.setEventDate(LocalDateTime.now());
        }
        // Logic to generate QR code could be here or in resource
        partyRepository.save(party);
        return party;
    }

    public List<Party> getAllParties() {
        return partyRepository.findAll();
    }

    public Optional<Party> getParty(Long id) {
        return partyRepository.findById(id);
    }
}
