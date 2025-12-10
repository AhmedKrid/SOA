# PartySnap Tests

Integration and API tests for PartySnap application.

## Test Structure

```
tests/
├── api-tests/
│   ├── rest-tests/      # REST API tests
│   └── soap-tests/      # SOAP service tests
└── arquillian-tests/    # Jakarta EE container tests
```

## Running Tests

### Backend Tests

```bash
cd backend
mvn test                 # Unit tests
mvn verify               # Integration tests
```

### REST API Tests

Using REST Assured (see backend tests):

```bash
mvn test -Dtest=*ResourceTest
```

### SOAP Tests

Using SoapUI or backend integration tests:

```bash
mvn test -Dtest=*WebServiceTest
```

## Test Coverage

Run with coverage:

```bash
mvn clean verify jacoco:report
```

View coverage report at `target/site/jacoco/index.html`

## Writing Tests

### REST API Test Example

```java
@Test
public void testCreateParty() {
    given()
        .contentType("application/json")
        .body(partyDTO)
    .when()
        .post("/api/parties")
    .then()
        .statusCode(201)
        .body("name", equalTo("Test Party"));
}
```

### SOAP Test Example

```java
@Test
public void testGenerateQRCode() {
    QRCodeRequest request = new QRCodeRequest();
    request.setPartyId(1L);
    
    QRCodeResponse response = qrCodeService.generateQRCode(request);
    
    assertTrue(response.isSuccess());
    assertNotNull(response.getQrCodeImage());
}
```

## Continuous Integration

Tests are automatically run on:
- Pull requests
- Commits to main branch
- Scheduled nightly builds
