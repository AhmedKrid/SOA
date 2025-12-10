package com.partysnap.rest;

import com.partysnap.dto.PartyDTO;
import com.partysnap.entity.Party;
import com.partysnap.service.PartyService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.net.URI;
import java.util.List;
import java.util.stream.Collectors;

@Path("/parties")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class PartyResource {

    @Inject
    private PartyService partyService;

    @POST
    public Response createParty(PartyDTO partyDTO) {
        Party party = new Party();
        party.setName(partyDTO.getName());
        party.setHostName(partyDTO.getHostName());
        party.setEventDate(partyDTO.getEventDate());

        Party created = partyService.createParty(party);

        partyDTO.setId(created.getId());
        partyDTO.setQrCode(created.getQrCode()); // Assuming service generated it or null

        return Response.created(URI.create("/parties/" + created.getId())).entity(partyDTO).build();
    }

    @GET
    public List<PartyDTO> getAllParties() {
        return partyService.getAllParties().stream()
                .map(p -> new PartyDTO(p.getId(), p.getName(), p.getHostName(), p.getEventDate(), p.getQrCode()))
                .collect(Collectors.toList());
    }

    @GET
    @Path("/{id}")
    public Response getParty(@PathParam("id") Long id) {
        return partyService.getParty(id)
                .map(p -> new PartyDTO(p.getId(), p.getName(), p.getHostName(), p.getEventDate(), p.getQrCode()))
                .map(dto -> Response.ok(dto).build())
                .orElse(Response.status(Response.Status.NOT_FOUND).build());
    }
}
