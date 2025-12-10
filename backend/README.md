# PartySnap Backend

Jakarta EE 10 backend for the PartySnap application - a real-time party photo sharing platform.

## 🚀 Technology Stack

- **Jakarta EE 10** - Enterprise Java Platform
- **JAX-RS** - RESTful Web Services
- **JAX-WS** - SOAP Web Services
- **JPA/Hibernate** - Database ORM
- **WebSocket** - Real-time Communication
- **JAXB** - XML Binding
- **EJB** - Enterprise Java Beans
- **CDI** - Dependency Injection

## 📁 Project Structure

```
backend/
├── src/main/java/com/partysnap/
│   ├── config/          # Application configuration
│   ├── entity/          # JPA entities
│   ├── repository/      # Data access layer
│   ├── service/         # Business logic (EJB)
│   ├── rest/            # REST API endpoints
│   ├── soap/            # SOAP web services
│   ├── websocket/       # WebSocket endpoints
│   ├── dto/             # Data transfer objects
│   ├── mapper/          # Entity-DTO mappers
│   ├── xml/             # XML handling (JAXB)
│   ├── util/            # Utility classes
│   └── exception/       # Exception handling
│
└── src/main/resources/
    ├── META-INF/        # JPA & CDI configuration
    ├── xsd/             # XML schemas
    ├── wsdl/            # SOAP WSDL files
    └── sql/             # Database scripts
```

## 🔧 Building the Project

### Prerequisites
- Java 17 or higher
- Maven 3.8+
- MySQL 8.0+ or Azure SQL Database
- WildFly 27+ or Payara 6+

### Build Commands

```bash
# Clean and build
mvn clean package

# Build without tests
mvn clean package -DskipTests

# Run tests
mvn test

# Deploy to WildFly
mvn wildfly:deploy

# Build for Azure
mvn clean package -Pazure
```

## 🗄️ Database Setup

1. Create a MySQL database:
```sql
CREATE DATABASE partysnap;
```

2. Update `persistence.xml` with your database credentials

3. Run schema initialization:
```bash
mysql -u root -p partysnap < src/main/resources/sql/schema.sql
mysql -u root -p partysnap < src/main/resources/sql/data.sql
```

## 🚀 Deployment

### WildFly
```bash
# Start WildFly
./wildfly/bin/standalone.sh

# Deploy
mvn wildfly:deploy
```

### Payara
```bash
# Start Payara
./payara/bin/asadmin start-domain

# Deploy
./payara/bin/asadmin deploy target/partysnap.war
```

## 📡 API Endpoints

### REST API (JAX-RS)
- `GET /api/parties` - List all parties
- `POST /api/parties` - Create new party
- `GET /api/parties/{id}` - Get party details
- `POST /api/photos/upload` - Upload photo
- `GET /api/countdown/{partyId}` - Get countdown status

### SOAP Services (JAX-WS)
- QRCode Service - Generate and validate QR codes
- Countdown Sync Service - Synchronize countdown timers
- Photo Validation Service - Validate uploaded photos

### WebSocket
- `/ws/countdown/{partyId}` - Real-time countdown updates
- `/ws/photos/{partyId}` - Real-time photo uploads

## 🧪 Testing

```bash
# Run all tests
mvn test

# Run integration tests
mvn verify

# REST API tests with REST Assured
mvn test -Dtest=*ResourceTest
```

## 🔐 Configuration

### Database Configuration
Edit `src/main/resources/META-INF/persistence.xml`

### CORS Configuration
Edit `src/main/java/com/partysnap/config/CORSFilter.java`

### AI Service (Cerebras)
Set environment variable:
```bash
export CEREBRAS_API_KEY=your_api_key_here
```

## 📦 Dependencies

Key dependencies include:
- Jakarta EE 10 API
- MySQL Connector
- ZXing (QR Code generation)
- Apache HttpClient (Cerebras API)
- JUnit 5 & Arquillian (Testing)

See `pom.xml` for complete dependency list.

## 🐳 Docker

Build and run with Docker:
```bash
docker build -t partysnap-backend .
docker run -p 8080:8080 partysnap-backend
```

## 📝 License

See LICENSE file in root directory.
