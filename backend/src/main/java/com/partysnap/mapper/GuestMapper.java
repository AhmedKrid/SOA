package com.partysnap.mapper;

import com.partysnap.dto.GuestDTO;
import com.partysnap.entity.Guest;
import com.partysnap.entity.Party;
import jakarta.enterprise.context.ApplicationScoped;

/**
 * Mapper for converting between Guest entity and GuestDTO
 */
@ApplicationScoped
public class GuestMapper {

    /**
     * Convert Guest entity to GuestDTO
     */
    public GuestDTO toDTO(Guest guest) {
        if (guest == null) {
            return null;
        }

        GuestDTO dto = new GuestDTO();
        dto.setId(guest.getId());
        dto.setName(guest.getName());

        if (guest.getParty() != null) {
            dto.setPartyId(guest.getParty().getId());
        }

        return dto;
    }

    /**
     * Convert GuestDTO to Guest entity
     * Note: Party relationship must be set separately
     */
    public Guest toEntity(GuestDTO dto) {
        if (dto == null) {
            return null;
        }

        Guest guest = new Guest();
        guest.setId(dto.getId());
        guest.setName(dto.getName());

        return guest;
    }

    /**
     * Convert GuestDTO to Guest entity with Party reference
     */
    public Guest toEntity(GuestDTO dto, Party party) {
        Guest guest = toEntity(dto);
        if (guest != null) {
            guest.setParty(party);
        }
        return guest;
    }

    /**
     * Update existing Guest entity from GuestDTO
     */
    public void updateEntityFromDTO(GuestDTO dto, Guest guest) {
        if (dto == null || guest == null) {
            return;
        }

        guest.setName(dto.getName());
    }
}
