# PartySnap 📸🎉

A real-time party photo sharing platform built with **Jakarta EE** backend and **Flutter** mobile app.

## 🎯 Overview

PartySnap allows party hosts to create events and generate QR codes. Guests scan the QR code to join the party and access a camera interface with a synchronized countdown timer. When the countdown reaches zero, all captured photos are simultaneously uploaded to a shared gallery visible to all guests.

## 🏗️ Architecture

- **Backend**: Jakarta EE 10 (JAX-RS, JAX-WS, JPA, WebSocket, JAXB)
- **Frontend**: Flutter mobile application
- **Database**: MySQL / Azure SQL
- **Server**: WildFly 27+ or Payara 6+

## 📁 Project Structure

```
SOA/
├── backend/              # Jakarta EE Backend
│   ├── src/
│   │   ├── main/java/    # Java source code
│   │   └── main/resources/ # Configuration & schemas
│   ├── pom.xml           # Maven configuration
│   ├── Dockerfile        # Backend container
│   └── README.md         # Backend documentation
│
├── frontend/             # Flutter Mobile App
│   ├── lib/              # Dart source code
│   ├── android/          # Android configuration
│   ├── ios/              # iOS configuration
│   ├── pubspec.yaml      # Flutter dependencies
│   └── README.md         # Frontend documentation
│
├── documentation/        # Project documentation
├── deployment/           # Deployment scripts & configs
├── database/             # Database scripts
└── tests/                # Integration tests
```

## 🚀 Quick Start

### Backend Setup

1. **Prerequisites**
   - Java 17+
   - Maven 3.8+
   - MySQL 8.0+
   - WildFly 27+ or Payara 6+

2. **Build & Deploy**
   ```bash
   cd backend
   mvn clean package
   mvn wildfly:deploy
   ```

3. **Configure Database**
   - Create database: `CREATE DATABASE partysnap;`
   - Update `persistence.xml` with credentials
   - Run SQL scripts from `backend/src/main/resources/sql/`

### Frontend Setup

1. **Prerequisites**
   - Flutter SDK 3.0+
   - Android Studio / Xcode
   - Dart 3.0+

2. **Install & Run**
   ```bash
   cd frontend
   flutter pub get
   flutter run
   ```

3. **Configure API**
   - Update `lib/config/api_config.dart` with backend URL

## 🔑 Key Features

### Backend
- ✅ **REST API** (JAX-RS) - Party, Guest, Photo management
- ✅ **SOAP Services** (JAX-WS) - QR Code, Countdown sync, Photo validation
- ✅ **WebSocket** - Real-time countdown & photo updates
- ✅ **XML Processing** (JAXB) - Data export/import with XSD validation
- ✅ **AI Integration** - Cerebras AI for photo captions
- ✅ **QR Code Generation** - ZXing library

### Frontend
- ✅ **QR Code Scanning** - Join parties instantly
- ✅ **Real-time Countdown** - Synchronized across all devices
- ✅ **Camera Integration** - Capture photos with countdown overlay
- ✅ **Shared Gallery** - View all party photos after countdown
- ✅ **Party Management** - Create and manage events
- ✅ **Guest List** - Track party attendees

## 📡 API Endpoints

### REST API
- `GET /api/parties` - List all parties
- `POST /api/parties` - Create party
- `GET /api/parties/{id}` - Get party details
- `POST /api/photos/upload` - Upload photo
- `GET /api/countdown/{partyId}` - Countdown status

### SOAP Services
- QRCode Service - `http://localhost:8080/partysnap/QRCodeService?wsdl`
- Countdown Service - `http://localhost:8080/partysnap/CountdownService?wsdl`
- Validation Service - `http://localhost:8080/partysnap/ValidationService?wsdl`

### WebSocket
- `/ws/countdown/{partyId}` - Real-time countdown
- `/ws/photos/{partyId}` - Real-time photo uploads

## 🧪 Testing

### Backend Tests
```bash
cd backend
mvn test                  # Unit tests
mvn verify                # Integration tests
```

### Frontend Tests
```bash
cd frontend
flutter test              # Widget tests
flutter test integration_test/  # Integration tests
```

## 🐳 Docker Deployment

```bash
# Build backend
cd backend
docker build -t partysnap-backend .

# Run with docker-compose
cd deployment
docker-compose up -d
```

## 📚 Documentation

- [Backend Documentation](./backend/README.md)
- [Frontend Documentation](./frontend/README.md)
- [API Documentation](./documentation/api-documentation/)
- [Deployment Guide](./documentation/deployment/)

## 🛠️ Technology Stack

### Backend
- Jakarta EE 10
- JAX-RS (REST)
- JAX-WS (SOAP)
- JPA/Hibernate
- WebSocket
- JAXB (XML)
- EJB, CDI
- MySQL
- ZXing (QR Codes)
- Apache HttpClient

### Frontend
- Flutter 3.0+
- Provider (State Management)
- Camera Plugin
- QR Code Scanner
- WebSocket Client
- HTTP Client

## 👥 Team

Built as part of SOA (Service-Oriented Architecture) course project.

## 📄 License

MIT License - see [LICENSE](./LICENSE) file for details.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📞 Support

For issues and questions, please open an issue in the repository.

---

**Built with ❤️ using Jakarta EE and Flutter**
