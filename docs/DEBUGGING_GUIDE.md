# PartySnap - Complete Debugging Guide 🐛

This comprehensive guide covers debugging strategies for the entire PartySnap application stack: backend (Jakarta EE), frontend (Flutter), database, and integration points.

---

## 📋 Table of Contents

1. [Backend Debugging (Jakarta EE)](#backend-debugging)
2. [Frontend Debugging (Flutter)](#frontend-debugging)
3. [Database Debugging](#database-debugging)
4. [Integration Debugging](#integration-debugging)
5. [Common Issues & Solutions](#common-issues)
6. [Debugging Tools & Setup](#debugging-tools)

---

## 🔧 Backend Debugging (Jakarta EE)

### 1. Enable Debug Mode in WildFly

#### Start WildFly in Debug Mode
```bash
# Windows
cd %WILDFLY_HOME%\bin
standalone.bat --debug

# Linux/Mac
cd $WILDFLY_HOME/bin
./standalone.sh --debug
```

Default debug port: **8787**

#### Configure Custom Debug Port
```bash
# Windows
standalone.bat --debug 5005

# Linux/Mac
./standalone.sh --debug 5005
```

### 2. IDE Configuration (IntelliJ IDEA)

1. **Create Remote Debug Configuration**
   - Go to: `Run` → `Edit Configurations`
   - Click `+` → `Remote JVM Debug`
   - Name: `WildFly Debug`
   - Host: `localhost`
   - Port: `8787` (or your custom port)
   - Click `OK`

2. **Start Debugging**
   - Set breakpoints in your code
   - Click `Debug` icon or press `Shift+F9`
   - Select `WildFly Debug` configuration

### 3. IDE Configuration (VS Code)

Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "java",
      "name": "Debug WildFly",
      "request": "attach",
      "hostName": "localhost",
      "port": 8787
    }
  ]
}
```

### 4. Enable Detailed Logging

#### Edit `persistence.xml`
```xml
<property name="hibernate.show_sql" value="true"/>
<property name="hibernate.format_sql" value="true"/>
<property name="hibernate.use_sql_comments" value="true"/>
```

#### WildFly Logging Configuration
Edit `standalone/configuration/standalone.xml`:
```xml
<logger category="com.partysnap">
    <level name="DEBUG"/>
</logger>
<logger category="org.hibernate.SQL">
    <level name="DEBUG"/>
</logger>
<logger category="org.hibernate.type.descriptor.sql.BasicBinder">
    <level name="TRACE"/>
</logger>
```

### 5. Monitor Server Logs

```bash
# Tail WildFly logs
tail -f %WILDFLY_HOME%/standalone/log/server.log

# Windows PowerShell
Get-Content -Path "$env:WILDFLY_HOME\standalone\log\server.log" -Wait -Tail 50
```

### 6. Debug REST Endpoints

#### Using cURL
```bash
# Test GET endpoint
curl -X GET http://localhost:8080/partysnap/api/parties -H "Accept: application/json"

# Test POST endpoint
curl -X POST http://localhost:8080/partysnap/api/parties \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Party","date":"2025-12-15T20:00:00"}'

# Verbose mode for debugging
curl -v -X GET http://localhost:8080/partysnap/api/parties
```

#### Using Postman
1. Import collection from `documentation/api-documentation/`
2. Set base URL: `http://localhost:8080/partysnap`
3. Enable console to see request/response details

### 7. Debug SOAP Services

#### Test SOAP Endpoint
```bash
# View WSDL
curl http://localhost:8080/partysnap/QRCodeService?wsdl

# Test SOAP request
curl -X POST http://localhost:8080/partysnap/QRCodeService \
  -H "Content-Type: text/xml" \
  -d @soap-request.xml
```

#### Sample SOAP Request (`soap-request.xml`)
```xml
<?xml version="1.0" encoding="UTF-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <generateQRCode xmlns="http://soap.partysnap.com/">
      <partyId>1</partyId>
    </generateQRCode>
  </soap:Body>
</soap:Envelope>
```

#### Using SoapUI
1. Create new SOAP project
2. Import WSDL: `http://localhost:8080/partysnap/QRCodeService?wsdl`
3. Test operations with sample data

### 8. Debug WebSocket Connections

#### Browser Console Test
```javascript
// Open browser console (F12)
const ws = new WebSocket('ws://localhost:8080/partysnap/ws/countdown/1');

ws.onopen = () => console.log('Connected');
ws.onmessage = (event) => console.log('Message:', event.data);
ws.onerror = (error) => console.error('Error:', error);
ws.onclose = () => console.log('Disconnected');

// Send message
ws.send(JSON.stringify({action: 'start'}));
```

### 9. Database Connection Issues

#### Verify DataSource in WildFly
```bash
# Connect to WildFly CLI
cd %WILDFLY_HOME%/bin
jboss-cli.bat --connect

# Check datasource
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
```

#### Create DataSource (if missing)
```bash
# In WildFly CLI
data-source add --name=PartySnapDS \
  --jndi-name=java:/PartySnapDS \
  --driver-name=mysql \
  --connection-url=jdbc:mysql://localhost:3306/partysnap \
  --user-name=root \
  --password=yourpassword
```

---

## 📱 Frontend Debugging (Flutter)

### 1. Enable Flutter DevTools

```bash
# Start Flutter DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Or run directly
dart devtools
```

Access at: `http://localhost:9100`

### 2. Run App in Debug Mode

```bash
# Debug mode with verbose logging
flutter run --debug -v

# Debug on specific device
flutter devices
flutter run -d <device-id>

# Hot reload: Press 'r'
# Hot restart: Press 'R'
# Open DevTools: Press 'w'
```

### 3. VS Code Debugging

Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter Debug",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define=API_URL=http://10.0.2.2:8080/partysnap"
      ]
    },
    {
      "name": "Flutter Profile",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "flutterMode": "profile"
    }
  ]
}
```

### 4. Android Studio Debugging

1. Open project in Android Studio
2. Set breakpoints in Dart code
3. Click `Debug` button (Shift+F9)
4. Use debugger panel to inspect variables

### 5. Print Debugging

```dart
// Simple print
print('Party ID: $partyId');

// Debug print (removed in release mode)
debugPrint('Debug info: $data');

// Pretty print JSON
import 'dart:convert';
debugPrint(JsonEncoder.withIndent('  ').convert(jsonData));

// Log levels
import 'package:flutter/foundation.dart';
if (kDebugMode) {
  print('Debug only message');
}
```

### 6. Network Debugging

#### Enable HTTP Logging
```dart
// Add to your HTTP client
import 'package:http/http.dart' as http;

class LoggingClient extends http.BaseClient {
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    print('Request: ${request.method} ${request.url}');
    print('Headers: ${request.headers}');
    
    final response = await _inner.send(request);
    
    print('Response: ${response.statusCode}');
    return response;
  }
}
```

#### Test API Connection
```dart
// Test backend connectivity
Future<void> testConnection() async {
  try {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/partysnap/api/parties'),
    );
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
  } catch (e) {
    print('Error: $e');
  }
}
```

### 7. WebSocket Debugging

```dart
import 'package:web_socket_channel/web_socket_channel.dart';

void debugWebSocket() {
  final channel = WebSocketChannel.connect(
    Uri.parse('ws://10.0.2.2:8080/partysnap/ws/countdown/1'),
  );

  channel.stream.listen(
    (message) {
      print('Received: $message');
    },
    onError: (error) {
      print('WebSocket Error: $error');
    },
    onDone: () {
      print('WebSocket Closed');
    },
  );
}
```

### 8. Camera Debugging

```dart
// List available cameras
import 'package:camera/camera.dart';

Future<void> debugCameras() async {
  final cameras = await availableCameras();
  for (var camera in cameras) {
    print('Camera: ${camera.name}');
    print('Direction: ${camera.lensDirection}');
    print('Sensor Orientation: ${camera.sensorOrientation}');
  }
}
```

### 9. Performance Profiling

```bash
# Run in profile mode
flutter run --profile

# Generate performance report
flutter run --profile --trace-startup

# Analyze build times
flutter build apk --analyze-size
```

### 10. Widget Inspector

```dart
// In your app
import 'package:flutter/material.dart';

void main() {
  debugPaintSizeEnabled = true;  // Show layout boundaries
  debugPaintBaselinesEnabled = true;  // Show text baselines
  debugPaintPointersEnabled = true;  // Show tap areas
  
  runApp(MyApp());
}
```

---

## 🗄️ Database Debugging

### 1. MySQL Connection Test

```bash
# Connect to MySQL
mysql -u root -p

# Select database
USE partysnap;

# Show tables
SHOW TABLES;

# Describe table structure
DESCRIBE parties;
DESCRIBE guests;
DESCRIBE photos;
```

### 2. Query Debugging

```sql
-- Check party data
SELECT * FROM parties;

-- Check guests for a party
SELECT g.* FROM guests g 
JOIN parties p ON g.party_id = p.id 
WHERE p.id = 1;

-- Check photos with countdown info
SELECT ph.*, p.name as party_name, p.countdown_time 
FROM photos ph 
JOIN parties p ON ph.party_id = p.id 
WHERE p.id = 1;

-- Check recent uploads
SELECT * FROM photos 
ORDER BY upload_time DESC 
LIMIT 10;
```

### 3. Enable MySQL Query Logging

```sql
-- Enable general query log
SET GLOBAL general_log = 'ON';
SET GLOBAL general_log_file = '/var/log/mysql/query.log';

-- Enable slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 2;
SET GLOBAL slow_query_log_file = '/var/log/mysql/slow.log';

-- View logs
-- Linux/Mac
tail -f /var/log/mysql/query.log

-- Windows
# Check MySQL data directory for log files
```

### 4. Check Database Performance

```sql
-- Show running queries
SHOW PROCESSLIST;

-- Show table status
SHOW TABLE STATUS FROM partysnap;

-- Analyze table
ANALYZE TABLE parties;

-- Check indexes
SHOW INDEX FROM parties;
```

### 5. Reset Database (Development)

```bash
# Backup first
mysqldump -u root -p partysnap > backup.sql

# Drop and recreate
mysql -u root -p -e "DROP DATABASE IF EXISTS partysnap; CREATE DATABASE partysnap;"

# Restore schema
mysql -u root -p partysnap < src/main/resources/sql/schema.sql

# Load sample data
mysql -u root -p partysnap < src/main/resources/sql/data.sql
```

---

## 🔗 Integration Debugging

### 1. Full Stack Testing Flow

#### Step 1: Verify Backend is Running
```bash
# Check if server is up
curl http://localhost:8080/partysnap/api/parties

# Expected: JSON response with parties list
```

#### Step 2: Verify Database Connection
```bash
# In WildFly CLI
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool

# Expected: "outcome" => "success"
```

#### Step 3: Test from Flutter App
```dart
// Add to your app for testing
Future<void> testBackendConnection() async {
  final url = 'http://10.0.2.2:8080/partysnap/api/parties';
  try {
    final response = await http.get(Uri.parse(url));
    print('Backend Status: ${response.statusCode}');
    print('Response: ${response.body}');
  } catch (e) {
    print('Connection Error: $e');
  }
}
```

### 2. Network Configuration

#### Android Emulator
- Backend URL: `http://10.0.2.2:8080/partysnap`
- WebSocket URL: `ws://10.0.2.2:8080/partysnap/ws/...`

#### iOS Simulator
- Backend URL: `http://localhost:8080/partysnap`
- WebSocket URL: `ws://localhost:8080/partysnap/ws/...`

#### Physical Device
- Find your computer's IP: `ipconfig` (Windows) or `ifconfig` (Linux/Mac)
- Backend URL: `http://<YOUR_IP>:8080/partysnap`
- Ensure firewall allows port 8080

### 3. CORS Issues

If you get CORS errors, verify `CORSFilter.java`:
```java
response.setHeader("Access-Control-Allow-Origin", "*");
response.setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
response.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
```

### 4. WebSocket Connection Issues

#### Backend Check
```bash
# Verify WebSocket endpoint is deployed
curl -i -N -H "Connection: Upgrade" \
  -H "Upgrade: websocket" \
  -H "Sec-WebSocket-Version: 13" \
  -H "Sec-WebSocket-Key: test" \
  http://localhost:8080/partysnap/ws/countdown/1
```

#### Frontend Check
```dart
// Add connection timeout
final channel = WebSocketChannel.connect(
  Uri.parse('ws://10.0.2.2:8080/partysnap/ws/countdown/1'),
).timeout(Duration(seconds: 10));
```

---

## ⚠️ Common Issues & Solutions

### Backend Issues

#### Issue: Application fails to deploy
**Solution:**
```bash
# Check WildFly logs
tail -f %WILDFLY_HOME%/standalone/log/server.log

# Common causes:
# 1. Port already in use
netstat -ano | findstr :8080

# 2. Missing dependencies
mvn dependency:tree

# 3. Invalid configuration
# Verify persistence.xml, web.xml, beans.xml
```

#### Issue: Database connection fails
**Solution:**
```bash
# 1. Verify MySQL is running
mysql -u root -p

# 2. Check DataSource configuration
# In WildFly CLI:
/subsystem=datasources/data-source=PartySnapDS:read-resource

# 3. Test connection
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
```

#### Issue: SOAP service not accessible
**Solution:**
```bash
# 1. Check WSDL is available
curl http://localhost:8080/partysnap/QRCodeService?wsdl

# 2. Verify @WebService annotation
# 3. Check web.xml servlet mapping
# 4. Review server logs for deployment errors
```

### Frontend Issues

#### Issue: Cannot connect to backend
**Solution:**
```dart
// 1. Verify URL is correct for your platform
// Android Emulator: http://10.0.2.2:8080
// iOS Simulator: http://localhost:8080
// Physical Device: http://<YOUR_IP>:8080

// 2. Check network permissions in AndroidManifest.xml
<uses-permission android:name="android.permission.INTERNET"/>

// 3. For Android 9+, allow cleartext traffic
// android/app/src/main/AndroidManifest.xml
android:usesCleartextTraffic="true"
```

#### Issue: Camera not working
**Solution:**
```dart
// 1. Check permissions in AndroidManifest.xml
<uses-permission android:name="android.permission.CAMERA"/>

// 2. Request runtime permissions
import 'package:permission_handler/permission_handler.dart';

await Permission.camera.request();

// 3. Verify camera is available
final cameras = await availableCameras();
if (cameras.isEmpty) {
  print('No cameras available');
}
```

#### Issue: QR Scanner not working
**Solution:**
```dart
// 1. Ensure camera permission granted
// 2. Check mobile_scanner configuration
// 3. Test with known QR code
// 4. Verify lighting conditions
```

### Database Issues

#### Issue: Schema not created
**Solution:**
```sql
-- Manually run schema
SOURCE /path/to/schema.sql;

-- Or
mysql -u root -p partysnap < schema.sql

-- Verify tables created
SHOW TABLES;
```

#### Issue: Foreign key constraint errors
**Solution:**
```sql
-- Disable foreign key checks temporarily
SET FOREIGN_KEY_CHECKS=0;

-- Run your operations

-- Re-enable
SET FOREIGN_KEY_CHECKS=1;
```

---

## 🛠️ Debugging Tools & Setup

### Essential Tools

1. **Backend**
   - IntelliJ IDEA Ultimate / Eclipse
   - Postman / Insomnia (API testing)
   - SoapUI (SOAP testing)
   - MySQL Workbench
   - WildFly Admin Console: `http://localhost:9990`

2. **Frontend**
   - Android Studio / VS Code
   - Flutter DevTools
   - Chrome DevTools (for web debugging)
   - Flipper (React Native style debugging)

3. **Network**
   - Wireshark (packet analysis)
   - Charles Proxy (HTTP/HTTPS debugging)
   - Fiddler (Windows)

### Quick Reference Commands

```bash
# Backend
mvn clean package                    # Build
mvn wildfly:deploy                   # Deploy
mvn test                            # Run tests
tail -f server.log                  # View logs

# Frontend
flutter run --debug                 # Debug mode
flutter run --release              # Release mode
flutter clean                      # Clean build
flutter doctor                     # Check setup
flutter logs                       # View logs

# Database
mysql -u root -p partysnap         # Connect
SHOW PROCESSLIST;                  # Active queries
SHOW TABLES;                       # List tables
DESCRIBE table_name;               # Table structure

# Docker (if using)
docker-compose up -d               # Start services
docker-compose logs -f backend     # View backend logs
docker-compose logs -f db          # View database logs
docker-compose down                # Stop services
```

### Environment Variables

Create `.env` file in project root:
```bash
# Backend
WILDFLY_HOME=/path/to/wildfly
DB_HOST=localhost
DB_PORT=3306
DB_NAME=partysnap
DB_USER=root
DB_PASSWORD=yourpassword
CEREBRAS_API_KEY=your_api_key

# Frontend
API_URL=http://localhost:8080/partysnap
WS_URL=ws://localhost:8080/partysnap
```

---

## 📞 Getting Help

### Log Locations

- **WildFly**: `%WILDFLY_HOME%/standalone/log/server.log`
- **MySQL**: `/var/log/mysql/error.log`
- **Flutter**: Console output during `flutter run`

### Enable Maximum Verbosity

```bash
# Backend - Edit standalone.xml
<console-handler name="CONSOLE">
    <level name="TRACE"/>
</console-handler>

# Frontend
flutter run -v --debug

# Database
SET GLOBAL general_log = 'ON';
```

### Useful Debug Flags

```bash
# Maven
mvn -X clean package              # Debug output
mvn -e test                       # Show errors

# Flutter
flutter run --verbose             # Verbose logging
flutter run --trace-startup       # Startup tracing
flutter analyze                   # Static analysis
```

---

## 🎯 Best Practices

1. **Always check logs first** - Most issues are logged
2. **Test components individually** - Backend → Database → Frontend
3. **Use version control** - Commit working states
4. **Document issues** - Keep track of solutions
5. **Test on multiple devices** - Emulator + Physical device
6. **Monitor performance** - Use profiling tools
7. **Keep dependencies updated** - But test after updates

---

**Happy Debugging! 🚀**
