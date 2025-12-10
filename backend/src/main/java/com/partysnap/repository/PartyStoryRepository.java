package com.partysnap.repository;

import com.partysnap.entity.PartyStory;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import java.util.Optional;

@RequestScoped
public class PartyStoryRepository {

    @Inject
    private EntityManager em;

    public void save(PartyStory story) {
        if (story.getId() == null) {
            em.persist(story);
        } else {
            em.merge(story);
        }
    }

    public Optional<PartyStory> findByPartyId(Long partyId) {
        return em.createQuery("SELECT s FROM PartyStory s WHERE s.party.id = :partyId", PartyStory.class)
                .setParameter("partyId", partyId)
                .getResultStream() // getResultStream or helper for single result
                .findFirst();
    }
}
