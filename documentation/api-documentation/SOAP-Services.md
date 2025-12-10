# PartySnap SOAP Services Documentation

## WSDL Locations

### QRCode Service
```
http://localhost:8080/partysnap/QRCodeService?wsdl
```

### Countdown Sync Service
```
http://localhost:8080/partysnap/CountdownService?wsdl
```

### Photo Validation Service
```
http://localhost:8080/partysnap/ValidationService?wsdl
```

---

## QRCode Service

### Operations

#### generateQRCode
Generates a QR code for a party.

**Request:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" 
                  xmlns:qr="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <qr:generateQRCode>
         <partyId>1</partyId>
         <partyName>Birthday Party 2025</partyName>
      </qr:generateQRCode>
   </soapenv:Body>
</soapenv:Envelope>
```

**Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:generateQRCodeResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <partyId>1</partyId>
            <qrCodeImage>base64EncodedImageData...</qrCodeImage>
            <success>true</success>
            <message>QR Code generated successfully</message>
         </return>
      </ns2:generateQRCodeResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

---

#### validateQRCode
Validates a scanned QR code.

**Request:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" 
                  xmlns:qr="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <qr:validateQRCode>
         <qrCodeData>encodedQRData</qrCodeData>
      </qr:validateQRCode>
   </soapenv:Body>
</soapenv:Envelope>
```

**Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:validateQRCodeResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <partyId>1</partyId>
            <valid>true</valid>
            <message>Valid QR code</message>
         </return>
      </ns2:validateQRCodeResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

---

## Countdown Sync Service

### Operations

#### syncCountdown
Synchronizes countdown across all devices.

**Request:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" 
                  xmlns:cd="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <cd:syncCountdown>
         <partyId>1</partyId>
         <currentTime>2025-12-31T19:30:00</currentTime>
      </cd:syncCountdown>
   </soapenv:Body>
</soapenv:Envelope>
```

**Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:syncCountdownResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <partyId>1</partyId>
            <targetTime>2025-12-31T20:00:00</targetTime>
            <remainingSeconds>1800</remainingSeconds>
            <synchronized>true</synchronized>
         </return>
      </ns2:syncCountdownResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

---

#### getCountdownStatus
Gets the current countdown status.

**Request:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" 
                  xmlns:cd="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <cd:getCountdownStatus>
         <partyId>1</partyId>
      </cd:getCountdownStatus>
   </soapenv:Body>
</soapenv:Envelope>
```

**Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:getCountdownStatusResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <partyId>1</partyId>
            <targetTime>2025-12-31T20:00:00</targetTime>
            <remainingSeconds>1800</remainingSeconds>
            <isActive>true</isActive>
         </return>
      </ns2:getCountdownStatusResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

---

## Photo Validation Service

### Operations

#### validatePhoto
Validates a photo before upload.

**Request:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" 
                  xmlns:pv="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <pv:validatePhoto>
         <partyId>1</partyId>
         <guestId>1</guestId>
         <imageData>base64EncodedImageData...</imageData>
         <fileSize>2048576</fileSize>
         <mimeType>image/jpeg</mimeType>
      </pv:validatePhoto>
   </soapenv:Body>
</soapenv:Envelope>
```

**Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:validatePhotoResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <valid>true</valid>
            <message>Photo is valid</message>
            <errors></errors>
         </return>
      </ns2:validatePhotoResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

**Validation Errors Response:**
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <ns2:validatePhotoResponse xmlns:ns2="http://soap.partysnap.com/">
         <return>
            <valid>false</valid>
            <message>Photo validation failed</message>
            <errors>
               <error>File size exceeds 5MB limit</error>
               <error>Invalid image format</error>
            </errors>
         </return>
      </ns2:validatePhotoResponse>
   </soapenv:Body>
</soapenv:Envelope>
```

---

## SOAP Faults

### Standard Fault Response
```xml
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">
   <soapenv:Body>
      <soapenv:Fault>
         <faultcode>soapenv:Server</faultcode>
         <faultstring>Party not found with ID: 999</faultstring>
         <detail>
            <ns2:PartyNotFoundException xmlns:ns2="http://exception.partysnap.com/">
               <message>Party not found with ID: 999</message>
            </ns2:PartyNotFoundException>
         </detail>
      </soapenv:Fault>
   </soapenv:Body>
</soapenv:Envelope>
```

---

## Testing SOAP Services

### Using SoapUI
1. Create new SOAP project
2. Import WSDL from service URL
3. Generate sample requests
4. Execute operations

### Using cURL
```bash
curl -X POST \
  http://localhost:8080/partysnap/QRCodeService \
  -H 'Content-Type: text/xml' \
  -d '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:qr="http://soap.partysnap.com/">
   <soapenv:Header/>
   <soapenv:Body>
      <qr:generateQRCode>
         <partyId>1</partyId>
         <partyName>Test Party</partyName>
      </qr:generateQRCode>
   </soapenv:Body>
</soapenv:Envelope>'
```

---

## Client Integration

### Java Client Example
```java
QRCodeService service = new QRCodeService();
QRCodeEndpoint port = service.getQRCodeEndpointPort();

QRCodeRequest request = new QRCodeRequest();
request.setPartyId(1L);
request.setPartyName("Birthday Party");

QRCodeResponse response = port.generateQRCode(request);
System.out.println("QR Code: " + response.getQrCodeImage());
```

### Flutter/Dart Client
See `frontend/lib/services/soap_service.dart` for implementation.

---

## Security Considerations
- SOAP services currently do not require authentication
- Future versions will implement WS-Security
- Use HTTPS in production
- Validate all input data
