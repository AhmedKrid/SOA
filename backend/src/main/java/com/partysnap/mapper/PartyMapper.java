package com.partysnap.mapper;

import com.partysnap.dto.PartyDTO;
import com.partysnap.entity.Party;
import jakarta.enterprise.context.ApplicationScoped;

/**
 * Mapper for converting between Party entity and PartyDTO
 */
@ApplicationScoped
public class PartyMapper {

    /**
     * Convert Party entity to PartyDTO
     */
    public PartyDTO toDTO(Party party) {
        if (party == null) {
            return null;
        }

        PartyDTO dto = new PartyDTO();
        dto.setId(party.getId());
        dto.setName(party.getName());
        dto.setHostName(party.getHostName());
        dto.setEventDate(party.getEventDate());
        dto.setQrCode(party.getQrCode());

        return dto;
    }

    /**
     * Convert PartyDTO to Party entity
     */
    public Party toEntity(PartyDTO dto) {
        if (dto == null) {
            return null;
        }

        Party party = new Party();
        party.setId(dto.getId());
        party.setName(dto.getName());
        party.setHostName(dto.getHostName());
        party.setEventDate(dto.getEventDate());
        party.setQrCode(dto.getQrCode());

        return party;
    }

    /**
     * Update existing Party entity from PartyDTO
     */
    public void updateEntityFromDTO(PartyDTO dto, Party party) {
        if (dto == null || party == null) {
            return;
        }

        party.setName(dto.getName());
        party.setHostName(dto.getHostName());
        party.setEventDate(dto.getEventDate());
        party.setQrCode(dto.getQrCode());
    }
}
