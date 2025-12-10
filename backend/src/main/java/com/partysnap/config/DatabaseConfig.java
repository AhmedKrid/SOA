package com.partysnap.config;

import jakarta.enterprise.context.ApplicationScoped;
import jakarta.enterprise.inject.Produces;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

@ApplicationScoped
public class DatabaseConfig {

    @PersistenceContext(unitName = "partySnapPU")
    private EntityManager em;

    @Produces
    public EntityManager getEntityManager() {
        return em;
    }
}
