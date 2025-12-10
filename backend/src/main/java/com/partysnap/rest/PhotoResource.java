package com.partysnap.rest;

import com.partysnap.dto.PhotoDTO;
import com.partysnap.entity.Photo;
import com.partysnap.service.PhotoService;
import jakarta.inject.Inject;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.List;
import java.util.stream.Collectors;

@Path("/photos")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class PhotoResource {

    @Inject
    private PhotoService photoService;

    @POST
    public Response uploadPhoto(PhotoDTO photoDTO) {
        Photo photo = new Photo();
        photo.setImageUrl(photoDTO.getImageUrl());
        photo.setBase64Content(photoDTO.getBase64Content());

        // Assuming partyId is mandatory
        if (photoDTO.getPartyId() == null) {
            return Response.status(Response.Status.BAD_REQUEST).entity("Party ID required").build();
        }

        Photo saved = photoService.savePhoto(photoDTO.getPartyId(), photoDTO.getGuestId(), photo);

        photoDTO.setId(saved.getId());
        photoDTO.setCapturedAt(saved.getCapturedAt());

        return Response.ok(photoDTO).build();
    }

    @GET
    @Path("/party/{partyId}")
    public List<PhotoDTO> getPhotos(@PathParam("partyId") Long partyId) {
        return photoService.getPhotosForParty(partyId).stream()
                .map(p -> new PhotoDTO(p.getId(), p.getImageUrl(), p.getCapturedAt(), p.getParty().getId(),
                        p.getGuest() != null ? p.getGuest().getId() : null))
                .collect(Collectors.toList());
    }
}
