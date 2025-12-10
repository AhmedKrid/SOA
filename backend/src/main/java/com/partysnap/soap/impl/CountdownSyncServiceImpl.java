package com.partysnap.soap.impl;

import com.partysnap.soap.endpoint.CountdownSyncWebService;
import com.partysnap.soap.model.CountdownRequest;
import com.partysnap.soap.model.CountdownResponse;
import jakarta.jws.WebService;

@WebService(endpointInterface = "com.partysnap.soap.endpoint.CountdownSyncWebService", serviceName = "CountdownSyncService", portName = "CountdownSyncPort", targetNamespace = "http://soap.partysnap.com/")
public class CountdownSyncServiceImpl implements CountdownSyncWebService {

    @Override
    public CountdownResponse getRemainingTime(CountdownRequest request) {
        CountdownResponse response = new CountdownResponse();
        // Mock logic: standard 60 seconds or calculated based on party start time
        response.setRemainingSeconds(60L);
        return response;
    }
}
