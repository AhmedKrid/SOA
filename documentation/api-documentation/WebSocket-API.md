# PartySnap WebSocket API Documentation

## WebSocket Endpoints

### Base URL
```
ws://localhost:8080/partysnap/ws
```

---

## Countdown WebSocket

### Endpoint
```
ws://localhost:8080/partysnap/ws/countdown/{partyId}
```

### Description
Real-time countdown synchronization for all party guests.

### Connection
```javascript
const ws = new WebSocket('ws://localhost:8080/partysnap/ws/countdown/1');
```

### Messages Received

#### Countdown Update
Sent every second with remaining time.

```json
{
  "type": "countdown_update",
  "partyId": 1,
  "remainingSeconds": 3600,
  "targetTime": "2025-12-31T20:00:00",
  "isActive": true
}
```

#### Countdown Complete
Sent when countdown reaches zero.

```json
{
  "type": "countdown_complete",
  "partyId": 1,
  "message": "Countdown complete! Time to reveal photos!",
  "timestamp": "2025-12-31T20:00:00"
}
```

#### Countdown Started
Sent when countdown is manually started.

```json
{
  "type": "countdown_started",
  "partyId": 1,
  "targetTime": "2025-12-31T20:00:00",
  "message": "Countdown started"
}
```

#### Countdown Stopped
Sent when countdown is manually stopped.

```json
{
  "type": "countdown_stopped",
  "partyId": 1,
  "message": "Countdown stopped by host"
}
```

### Messages Sent

#### Subscribe
```json
{
  "action": "subscribe",
  "partyId": 1
}
```

#### Unsubscribe
```json
{
  "action": "unsubscribe",
  "partyId": 1
}
```

---

## Photo Upload WebSocket

### Endpoint
```
ws://localhost:8080/partysnap/ws/photos/{partyId}
```

### Description
Real-time photo upload notifications for all party guests.

### Connection
```javascript
const ws = new WebSocket('ws://localhost:8080/partysnap/ws/photos/1');
```

### Messages Received

#### Photo Uploaded
Sent when a new photo is uploaded.

```json
{
  "type": "photo_uploaded",
  "partyId": 1,
  "photoId": 123,
  "guestId": 5,
  "guestName": "Jane Smith",
  "imageUrl": "https://storage.example.com/photos/123.jpg",
  "caption": "AI-generated caption",
  "uploadedAt": "2025-12-31T20:00:05"
}
```

#### Batch Upload Complete
Sent when countdown completes and all photos are uploaded.

```json
{
  "type": "batch_upload_complete",
  "partyId": 1,
  "totalPhotos": 25,
  "message": "All photos have been uploaded!",
  "timestamp": "2025-12-31T20:00:30"
}
```

#### Photo Deleted
Sent when a photo is deleted.

```json
{
  "type": "photo_deleted",
  "partyId": 1,
  "photoId": 123,
  "message": "Photo removed"
}
```

### Messages Sent

#### Subscribe
```json
{
  "action": "subscribe",
  "partyId": 1,
  "guestId": 5
}
```

#### Upload Status
```json
{
  "action": "upload_status",
  "partyId": 1,
  "guestId": 5,
  "status": "uploading"
}
```

---

## Error Messages

### Connection Error
```json
{
  "type": "error",
  "code": "CONNECTION_ERROR",
  "message": "Failed to establish WebSocket connection",
  "timestamp": "2025-12-31T19:30:00"
}
```

### Invalid Party
```json
{
  "type": "error",
  "code": "INVALID_PARTY",
  "message": "Party not found with ID: 999",
  "timestamp": "2025-12-31T19:30:00"
}
```

### Unauthorized
```json
{
  "type": "error",
  "code": "UNAUTHORIZED",
  "message": "You are not authorized to access this party",
  "timestamp": "2025-12-31T19:30:00"
}
```

---

## Client Implementation Examples

### JavaScript/Browser
```javascript
const countdownWs = new WebSocket('ws://localhost:8080/partysnap/ws/countdown/1');

countdownWs.onopen = () => {
  console.log('Connected to countdown WebSocket');
  countdownWs.send(JSON.stringify({ action: 'subscribe', partyId: 1 }));
};

countdownWs.onmessage = (event) => {
  const data = JSON.parse(event.data);
  console.log('Countdown update:', data);
  
  if (data.type === 'countdown_update') {
    updateCountdownDisplay(data.remainingSeconds);
  } else if (data.type === 'countdown_complete') {
    showPhotoGallery();
  }
};

countdownWs.onerror = (error) => {
  console.error('WebSocket error:', error);
};

countdownWs.onclose = () => {
  console.log('WebSocket connection closed');
};
```

### Flutter/Dart
```dart
import 'package:web_socket_channel/web_socket_channel.dart';

final channel = WebSocketChannel.connect(
  Uri.parse('ws://localhost:8080/partysnap/ws/countdown/1'),
);

// Listen to messages
channel.stream.listen((message) {
  final data = jsonDecode(message);
  print('Received: $data');
  
  if (data['type'] == 'countdown_update') {
    updateCountdown(data['remainingSeconds']);
  }
});

// Send message
channel.sink.add(jsonEncode({
  'action': 'subscribe',
  'partyId': 1,
}));

// Close connection
channel.sink.close();
```

---

## Connection Lifecycle

1. **Connect**: Client establishes WebSocket connection
2. **Subscribe**: Client sends subscribe message with party ID
3. **Receive Updates**: Server sends real-time updates
4. **Unsubscribe** (optional): Client sends unsubscribe message
5. **Disconnect**: Connection is closed

---

## Best Practices

1. **Reconnection**: Implement automatic reconnection on connection loss
2. **Heartbeat**: Send periodic ping messages to keep connection alive
3. **Error Handling**: Handle all error types gracefully
4. **Resource Cleanup**: Always close WebSocket connections when done
5. **Message Validation**: Validate all incoming messages before processing

---

## Performance Considerations

- Maximum 100 concurrent connections per party
- Messages are sent every 1 second for countdown updates
- Photo upload notifications are sent immediately
- Connection timeout: 5 minutes of inactivity
- Automatic cleanup of closed connections

---

## Security

- WebSocket connections should use WSS (secure) in production
- Validate party ID and guest ID on connection
- Implement rate limiting to prevent abuse
- Use authentication tokens in future versions
