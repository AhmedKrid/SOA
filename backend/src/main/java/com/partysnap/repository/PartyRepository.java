package com.partysnap.repository;

import com.partysnap.entity.Party;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

@RequestScoped
public class PartyRepository {

    @Inject
    private EntityManager em;

    public void save(Party party) {
        if (party.getId() == null) {
            em.persist(party);
        } else {
            em.merge(party);
        }
    }

    public Optional<Party> findById(Long id) {
        return Optional.ofNullable(em.find(Party.class, id));
    }

    public List<Party> findAll() {
        return em.createQuery("SELECT p FROM Party p", Party.class).getResultList();
    }

    public void delete(Party party) {
        if (em.contains(party)) {
            em.remove(party);
        } else {
            em.remove(em.merge(party));
        }
    }
}
