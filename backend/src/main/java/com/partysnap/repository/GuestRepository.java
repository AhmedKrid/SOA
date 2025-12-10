package com.partysnap.repository;

import com.partysnap.entity.Guest;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

@RequestScoped
public class GuestRepository {

    @Inject
    private EntityManager em;

    public void save(Guest guest) {
        if (guest.getId() == null) {
            em.persist(guest);
        } else {
            em.merge(guest);
        }
    }

    public Optional<Guest> findById(Long id) {
        return Optional.ofNullable(em.find(Guest.class, id));
    }

    public List<Guest> findByPartyId(Long partyId) {
        return em.createQuery("SELECT g FROM Guest g WHERE g.party.id = :partyId", Guest.class)
                .setParameter("partyId", partyId)
                .getResultList();
    }
}
