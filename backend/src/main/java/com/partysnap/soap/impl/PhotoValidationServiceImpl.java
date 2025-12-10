package com.partysnap.soap.impl;

import com.partysnap.soap.endpoint.PhotoValidationWebService;
import com.partysnap.soap.model.ValidationRequest;
import jakarta.jws.WebService;

@WebService(endpointInterface = "com.partysnap.soap.endpoint.PhotoValidationWebService", serviceName = "PhotoValidationService", portName = "PhotoValidationPort", targetNamespace = "http://soap.partysnap.com/")
public class PhotoValidationServiceImpl implements PhotoValidationWebService {

    @Override
    public boolean validatePhoto(ValidationRequest request) {
        // Mock validation
        return request.getPhotoId() != null;
    }
}
