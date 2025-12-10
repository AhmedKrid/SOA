package com.partysnap.soap.endpoint;

import com.partysnap.soap.model.CountdownRequest;
import com.partysnap.soap.model.CountdownResponse;
import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

@WebService(name = "CountdownSyncService", targetNamespace = "http://soap.partysnap.com/")
public interface CountdownSyncWebService {

    @WebMethod
    CountdownResponse getRemainingTime(@WebParam(name = "request") CountdownRequest request);
}
