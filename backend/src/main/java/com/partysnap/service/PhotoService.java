package com.partysnap.service;

import com.partysnap.entity.Guest;
import com.partysnap.entity.Party;
import com.partysnap.entity.Photo;
import com.partysnap.repository.GuestRepository;
import com.partysnap.repository.PartyRepository;
import com.partysnap.repository.PhotoRepository;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.transaction.Transactional;
import java.time.LocalDateTime;
import java.util.List;

@RequestScoped
public class PhotoService {

    @Inject
    private PhotoRepository photoRepository;

    @Inject
    private PartyRepository partyRepository;

    @Inject
    private GuestRepository guestRepository;

    @Transactional
    public Photo savePhoto(Long partyId, Long guestId, Photo photo) {
        Party party = partyRepository.findById(partyId)
                .orElseThrow(() -> new IllegalArgumentException("Party not found"));

        if (guestId != null) {
            Guest guest = guestRepository.findById(guestId)
                    .orElseThrow(() -> new IllegalArgumentException("Guest not found"));
            photo.setGuest(guest);
        }

        photo.setParty(party);
        if (photo.getCapturedAt() == null) {
            photo.setCapturedAt(LocalDateTime.now());
        }

        photoRepository.save(photo);
        return photo;
    }

    public List<Photo> getPhotosForParty(Long partyId) {
        return photoRepository.findByPartyId(partyId);
    }

    public Photo getPhoto(Long id) {
        return photoRepository.findById(id).orElse(null);
    }
}
