package com.partysnap.soap.endpoint;

import com.partysnap.soap.model.QRCodeRequest;
import com.partysnap.soap.model.QRCodeResponse;
import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

@WebService(name = "QRCodeService", targetNamespace = "http://soap.partysnap.com/")
public interface QRCodeWebService {

    @WebMethod
    QRCodeResponse generateQRCode(@WebParam(name = "request") QRCodeRequest request);
}
