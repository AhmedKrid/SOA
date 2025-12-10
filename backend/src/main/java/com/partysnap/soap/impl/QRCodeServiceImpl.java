package com.partysnap.soap.impl;

import com.partysnap.soap.endpoint.QRCodeWebService;
import com.partysnap.soap.model.QRCodeRequest;
import com.partysnap.soap.model.QRCodeResponse;
import com.partysnap.util.QRCodeGenerator;
import jakarta.jws.WebService;

@WebService(endpointInterface = "com.partysnap.soap.endpoint.QRCodeWebService", serviceName = "QRCodeService", portName = "QRCodePort", targetNamespace = "http://soap.partysnap.com/")
public class QRCodeServiceImpl implements QRCodeWebService {

    @Override
    public QRCodeResponse generateQRCode(QRCodeRequest request) {
        QRCodeResponse response = new QRCodeResponse();
        try {
            // Generating QR for Party ID or Name
            String data = "PARTY:" + request.getPartyId() + ":" + request.getPartyName();
            String base64 = QRCodeGenerator.generateQRCodeImage(data, 250, 250);
            response.setBase64Image(base64);
        } catch (Exception e) {
            e.printStackTrace(); // Handle error gracefully in real app
        }
        return response;
    }
}
