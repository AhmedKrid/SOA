package com.partysnap.repository;

import com.partysnap.entity.Photo;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

@RequestScoped
public class PhotoRepository {

    @Inject
    private EntityManager em;

    public void save(Photo photo) {
        if (photo.getId() == null) {
            em.persist(photo);
        } else {
            em.merge(photo);
        }
    }

    public Optional<Photo> findById(Long id) {
        return Optional.ofNullable(em.find(Photo.class, id));
    }

    public List<Photo> findByPartyId(Long partyId) {
        return em.createQuery("SELECT p FROM Photo p WHERE p.party.id = :partyId", Photo.class)
                .setParameter("partyId", partyId)
                .getResultList();
    }
}
