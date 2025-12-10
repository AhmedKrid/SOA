# PartySnap Mobile App

Flutter mobile application for the PartySnap party photo sharing platform.

## Architecture

The mobile app follows a clean architecture pattern with:

- **Config**: API endpoints, WebSocket URLs, app configuration, and theme settings
- **Models**: Data models (Party, Guest, Photo, PartyStory)
- **Services**: API services (REST, SOAP, WebSocket), photo handling, and local storage
- **Providers**: State management using Provider pattern
- **Screens**: UI screens organized by user role (Owner, Guest, Shared)
- **Widgets**: Reusable UI components
- **Utils**: Helper utilities for permissions, date formatting, QR scanning, etc.

## Features

- Create and manage parties
- QR code generation and scanning for party joining
- Real-time synchronized countdown for photo taking
- Camera integration with countdown overlay
- Photo upload and gallery viewing
- Guest management
- WebSocket support for real-time updates
- SOAP service integration for QR codes and validation

## Setup

1. Install dependencies:
```bash
flutter pub get
```

2. Update API endpoints in `lib/config/api_config.dart` to match your backend server

3. Run the app:
```bash
flutter run
```

## Permissions

The app requires:
- Camera permission (for taking photos and scanning QR codes)
- Photo library permission (for selecting photos)
- Internet permission (for API calls)

These are configured in:
- Android: `android/app/src/main/AndroidManifest.xml`
- iOS: `ios/Runner/Info.plist`

## Backend Integration

The app connects to a Jakarta EE backend with:
- REST API (JAX-RS) for CRUD operations
- SOAP services (JAX-WS) for QR codes and validation
- WebSocket for real-time countdown synchronization

Update the base URLs in `lib/config/api_config.dart` to match your backend deployment.

