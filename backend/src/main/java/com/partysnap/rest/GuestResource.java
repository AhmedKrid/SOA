package com.partysnap.rest;

import com.partysnap.dto.GuestDTO;
import com.partysnap.entity.Guest;
import com.partysnap.service.GuestService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.List;
import java.util.stream.Collectors;

@Path("/guests")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class GuestResource {

    @Inject
    private GuestService guestService;

    @POST
    @Path("/party/{partyId}")
    public Response addGuest(@PathParam("partyId") Long partyId, GuestDTO guestDTO) {
        Guest guest = new Guest();
        guest.setName(guestDTO.getName());

        Guest created = guestService.addGuestToParty(partyId, guest);
        guestDTO.setId(created.getId());
        guestDTO.setPartyId(partyId);

        return Response.ok(guestDTO).build();
    }

    @GET
    @Path("/party/{partyId}")
    public List<GuestDTO> getGuests(@PathParam("partyId") Long partyId) {
        return guestService.getGuestsForParty(partyId).stream()
                .map(g -> new GuestDTO(g.getId(), g.getName(), g.getParty().getId()))
                .collect(Collectors.toList());
    }
}
