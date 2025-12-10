# PartySnap REST API Documentation

## Base URL
```
http://localhost:8080/partysnap/api
```

## Authentication
Currently, the API does not require authentication. Future versions will implement JWT-based authentication.

---

## Party Endpoints

### Create Party
**POST** `/parties`

Creates a new party and generates a QR code.

**Request Body:**
```json
{
  "name": "Birthday Party 2025",
  "hostName": "John Doe",
  "eventDate": "2025-12-31T20:00:00"
}
```

**Response:** `201 Created`
```json
{
  "id": 1,
  "name": "Birthday Party 2025",
  "hostName": "John Doe",
  "eventDate": "2025-12-31T20:00:00",
  "qrCode": "base64EncodedQRCodeImage..."
}
```

---

### Get All Parties
**GET** `/parties`

Retrieves all parties.

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "name": "Birthday Party 2025",
    "hostName": "John Doe",
    "eventDate": "2025-12-31T20:00:00",
    "qrCode": "base64EncodedQRCodeImage..."
  }
]
```

---

### Get Party by ID
**GET** `/parties/{id}`

Retrieves a specific party.

**Response:** `200 OK`
```json
{
  "id": 1,
  "name": "Birthday Party 2025",
  "hostName": "John Doe",
  "eventDate": "2025-12-31T20:00:00",
  "qrCode": "base64EncodedQRCodeImage..."
}
```

---

### Update Party
**PUT** `/parties/{id}`

Updates party details.

**Request Body:**
```json
{
  "name": "Updated Party Name",
  "hostName": "John Doe",
  "eventDate": "2025-12-31T21:00:00"
}
```

**Response:** `200 OK`

---

### Delete Party
**DELETE** `/parties/{id}`

Deletes a party.

**Response:** `204 No Content`

---

## Guest Endpoints

### Join Party
**POST** `/guests`

Adds a guest to a party.

**Request Body:**
```json
{
  "partyId": 1,
  "name": "Jane Smith",
  "email": "jane@example.com"
}
```

**Response:** `201 Created`
```json
{
  "id": 1,
  "partyId": 1,
  "name": "Jane Smith",
  "email": "jane@example.com",
  "joinedAt": "2025-12-10T15:30:00"
}
```

---

### Get Party Guests
**GET** `/guests/party/{partyId}`

Retrieves all guests for a party.

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "partyId": 1,
    "name": "Jane Smith",
    "email": "jane@example.com",
    "joinedAt": "2025-12-10T15:30:00"
  }
]
```

---

## Photo Endpoints

### Upload Photo
**POST** `/photos/upload`

Uploads a photo to a party.

**Request Body:** `multipart/form-data`
- `partyId`: Long
- `guestId`: Long
- `image`: File (JPEG/PNG)

**Response:** `201 Created`
```json
{
  "id": 1,
  "partyId": 1,
  "guestId": 1,
  "imageUrl": "https://storage.example.com/photos/1.jpg",
  "caption": "AI-generated caption",
  "uploadedAt": "2025-12-31T20:00:01"
}
```

---

### Get Party Photos
**GET** `/photos/party/{partyId}`

Retrieves all photos for a party.

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "partyId": 1,
    "guestId": 1,
    "imageUrl": "https://storage.example.com/photos/1.jpg",
    "caption": "AI-generated caption",
    "uploadedAt": "2025-12-31T20:00:01"
  }
]
```

---

### Delete Photo
**DELETE** `/photos/{id}`

Deletes a photo.

**Response:** `204 No Content`

---

## Countdown Endpoints

### Get Countdown Status
**GET** `/countdown/{partyId}`

Gets the countdown status for a party.

**Response:** `200 OK`
```json
{
  "partyId": 1,
  "targetTime": "2025-12-31T20:00:00",
  "remainingSeconds": 3600,
  "isActive": true
}
```

---

### Start Countdown
**POST** `/countdown/{partyId}/start`

Starts the countdown for a party.

**Response:** `200 OK`

---

### Stop Countdown
**POST** `/countdown/{partyId}/stop`

Stops the countdown for a party.

**Response:** `200 OK`

---

## AI Endpoints

### Generate Caption
**POST** `/ai/caption`

Generates an AI caption for a photo.

**Request Body:**
```json
{
  "imageUrl": "https://storage.example.com/photos/1.jpg"
}
```

**Response:** `200 OK`
```json
{
  "caption": "A group of friends celebrating at a birthday party"
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "error": "Bad Request",
  "message": "Invalid input data",
  "timestamp": "2025-12-10T15:30:00"
}
```

### 404 Not Found
```json
{
  "error": "Not Found",
  "message": "Party not found with ID: 999",
  "timestamp": "2025-12-10T15:30:00"
}
```

### 500 Internal Server Error
```json
{
  "error": "Internal Server Error",
  "message": "An unexpected error occurred",
  "timestamp": "2025-12-10T15:30:00"
}
```

---

## Rate Limiting
Currently no rate limiting is implemented. Future versions will include rate limiting.

## CORS
CORS is enabled for all origins in development. Configure `CORSFilter.java` for production.
