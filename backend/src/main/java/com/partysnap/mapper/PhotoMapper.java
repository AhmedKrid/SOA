package com.partysnap.mapper;

import com.partysnap.dto.PhotoDTO;
import com.partysnap.entity.Guest;
import com.partysnap.entity.Party;
import com.partysnap.entity.Photo;
import jakarta.enterprise.context.ApplicationScoped;

/**
 * Mapper for converting between Photo entity and PhotoDTO
 */
@ApplicationScoped
public class PhotoMapper {

    /**
     * Convert Photo entity to PhotoDTO
     */
    public PhotoDTO toDTO(Photo photo) {
        if (photo == null) {
            return null;
        }

        PhotoDTO dto = new PhotoDTO();
        dto.setId(photo.getId());
        dto.setImageUrl(photo.getImageUrl());
        dto.setBase64Content(photo.getBase64Content());
        dto.setCapturedAt(photo.getCapturedAt());

        if (photo.getParty() != null) {
            dto.setPartyId(photo.getParty().getId());
        }

        if (photo.getGuest() != null) {
            dto.setGuestId(photo.getGuest().getId());
        }

        return dto;
    }

    /**
     * Convert PhotoDTO to Photo entity
     * Note: Party and Guest relationships must be set separately
     */
    public Photo toEntity(PhotoDTO dto) {
        if (dto == null) {
            return null;
        }

        Photo photo = new Photo();
        photo.setId(dto.getId());
        photo.setImageUrl(dto.getImageUrl());
        photo.setBase64Content(dto.getBase64Content());
        photo.setCapturedAt(dto.getCapturedAt());

        return photo;
    }

    /**
     * Convert PhotoDTO to Photo entity with Party and Guest references
     */
    public Photo toEntity(PhotoDTO dto, Party party, Guest guest) {
        Photo photo = toEntity(dto);
        if (photo != null) {
            photo.setParty(party);
            photo.setGuest(guest);
        }
        return photo;
    }

    /**
     * Update existing Photo entity from PhotoDTO
     */
    public void updateEntityFromDTO(PhotoDTO dto, Photo photo) {
        if (dto == null || photo == null) {
            return;
        }

        photo.setImageUrl(dto.getImageUrl());
        photo.setBase64Content(dto.getBase64Content());
        photo.setCapturedAt(dto.getCapturedAt());
    }
}
