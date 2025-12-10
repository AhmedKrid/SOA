package com.partysnap.rest;

import com.partysnap.service.CountdownService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.HashMap;
import java.util.Map;

/**
 * REST Resource for managing party countdowns
 */
@Path("/countdown")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class CountdownResource {

    @Inject
    private CountdownService countdownService;

    /**
     * Start a countdown for a party
     * POST /countdown/start/{partyId}?duration=60
     */
    @POST
    @Path("/start/{partyId}")
    public Response startCountdown(
            @PathParam("partyId") Long partyId,
            @QueryParam("duration") @DefaultValue("60") int durationSeconds) {

        if (durationSeconds <= 0 || durationSeconds > 3600) {
            return Response.status(Response.Status.BAD_REQUEST)
                    .entity(createErrorResponse("Duration must be between 1 and 3600 seconds"))
                    .build();
        }

        countdownService.startCountdown(partyId, durationSeconds);

        Map<String, Object> response = new HashMap<>();
        response.put("message", "Countdown started");
        response.put("partyId", partyId);
        response.put("duration", durationSeconds);

        return Response.ok(response).build();
    }

    /**
     * Stop a countdown for a party
     * POST /countdown/stop/{partyId}
     */
    @POST
    @Path("/stop/{partyId}")
    public Response stopCountdown(@PathParam("partyId") Long partyId) {
        countdownService.stopCountdown(partyId);

        Map<String, Object> response = new HashMap<>();
        response.put("message", "Countdown stopped");
        response.put("partyId", partyId);

        return Response.ok(response).build();
    }

    /**
     * Get remaining time for a party's countdown
     * GET /countdown/status/{partyId}
     */
    @GET
    @Path("/status/{partyId}")
    public Response getCountdownStatus(@PathParam("partyId") Long partyId) {
        int remainingTime = countdownService.getRemainingTime(partyId);
        boolean isActive = countdownService.isCountdownActive(partyId);

        Map<String, Object> response = new HashMap<>();
        response.put("partyId", partyId);
        response.put("isActive", isActive);
        response.put("remainingSeconds", remainingTime);

        return Response.ok(response).build();
    }

    /**
     * Helper method to create error response
     */
    private Map<String, String> createErrorResponse(String message) {
        Map<String, String> error = new HashMap<>();
        error.put("error", message);
        return error;
    }
}
