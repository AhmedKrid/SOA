package com.partysnap.soap.endpoint;

import com.partysnap.soap.model.ValidationRequest;
import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

@WebService(name = "PhotoValidationService", targetNamespace = "http://soap.partysnap.com/")
public interface PhotoValidationWebService {

    @WebMethod
    boolean validatePhoto(@WebParam(name = "request") ValidationRequest request);
}
