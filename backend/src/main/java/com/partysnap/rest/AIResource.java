package com.partysnap.rest;

import com.partysnap.dto.CaptionRequestDTO;
import jakarta.enterprise.context.RequestScoped;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;

@Path("/ai")
@RequestScoped
public class AIResource {

    @POST
    @Path("/caption")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public Response generateCaption(CaptionRequestDTO request) {
        // Placeholder for Cerebras/AI service call
        return Response.ok("{\"caption\": \"A beautiful party moment!\"}").build();
    }
}
