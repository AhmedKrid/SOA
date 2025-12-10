# Complete Local Testing Guide - No Deployment Needed

## 🎯 Goal
Test everything locally to verify it works before deploying:
- ✅ Backend APIs working
- ✅ Flutter app on Android Emulator
- ✅ Flutter app on Physical Device (USB)
- ✅ Full integration testing

---

## Part 1: Backend Testing (Without Full Deployment)

### Option 1: Use Spring Boot Embedded Server (Simplest)

Since WildFly deployment is complex, let's use a simpler approach for testing.

#### Create a Simple Test Server

Create this file: `backend/src/test/java/com/partysnap/TestServer.java`

```java
package com.partysnap;

import org.eclipse.jetty.server.Server;
import org.eclipse.jetty.webapp.WebAppContext;

public class TestServer {
    public static void main(String[] args) throws Exception {
        Server server = new Server(8080);
        
        WebAppContext webapp = new WebAppContext();
        webapp.setContextPath("/partysnap");
        webapp.setWar("target/partysnap.war");
        
        server.setHandler(webapp);
        server.start();
        
        System.out.println("Server started at http://localhost:8080/partysnap");
        System.out.println("Press Ctrl+C to stop");
        
        server.join();
    }
}
```

#### Run Test Server

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend

# Build WAR
mvn clean package -DskipTests

# Run test server (if Jetty approach works)
# Otherwise, you MUST download WildFly
```

---

### Option 2: Quick WildFly Setup (Recommended)

**You need WildFly to test properly.** Here's the fastest way:

#### Download & Extract (5 minutes)

```powershell
# Download WildFly 27.0.1
# URL: https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip

# Extract to C:\wildfly-27.0.1.Final

# Set path
$env:WILDFLY_HOME = "C:\wildfly-27.0.1.Final"

# Start (Terminal 1)
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat

# Deploy (Terminal 2)
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

**That's it! Server running at http://localhost:8080**

---

## Part 2: Test Backend APIs with Postman

### Import Collection

1. Open Postman
2. Import: `C:\Users\ahmed\Desktop\SOA\PartySnap_API_Collection.json`

### Quick Test Sequence

#### 1. Create Party
```
POST http://localhost:8080/partysnap/api/parties
Body:
{
  "name": "Test Party",
  "hostName": "Ahmed",
  "eventDate": "2025-12-15T20:00:00"
}
```

#### 2. Get Parties
```
GET http://localhost:8080/partysnap/api/parties
```

#### 3. Create Guest
```
POST http://localhost:8080/partysnap/api/guests
Body:
{
  "name": "Test Guest",
  "partyId": 1
}
```

#### 4. Upload Photo
```
POST http://localhost:8080/partysnap/api/photos
Body:
{
  "partyId": 1,
  "guestId": 1,
  "imageUrl": "test.jpg",
  "base64Content": "data:image/jpeg;base64,/9j/4AAQ..."
}
```

**If all 4 work → Backend is good! ✅**

---

## Part 3: Flutter Testing

### Setup Flutter App

```powershell
cd C:\Users\ahmed\Desktop\SOA\frontend

# Get dependencies
flutter pub get

# Check devices
flutter devices
```

---

### Test on Android Emulator

#### 1. Start Emulator

```powershell
# List available emulators
emulator -list-avds

# Start an emulator (replace with your AVD name)
emulator -avd Pixel_5_API_33

# Or use Android Studio: Tools → Device Manager → Play button
```

#### 2. Configure Backend URL

Edit `frontend/lib/config/api_config.dart`:

```dart
class ApiConfig {
  // For Android Emulator
  static const String baseUrl = 'http://10.0.2.2:8080/partysnap';
  
  // For iOS Simulator
  // static const String baseUrl = 'http://localhost:8080/partysnap';
  
  // For Physical Device (replace with your PC's IP)
  // static const String baseUrl = 'http://192.168.1.100:8080/partysnap';
}
```

#### 3. Run Flutter App

```powershell
cd C:\Users\ahmed\Desktop\SOA\frontend

# Run on emulator
flutter run
```

**Press 'r' for hot reload, 'R' for hot restart**

---

### Test on Physical Device (USB)

#### 1. Enable USB Debugging on Phone

1. Go to **Settings → About Phone**
2. Tap **Build Number** 7 times (enables Developer Options)
3. Go to **Settings → Developer Options**
4. Enable **USB Debugging**

#### 2. Connect Phone via USB

```powershell
# Check if device is detected
adb devices

# Should show your device
```

#### 3. Find Your PC's IP Address

```powershell
# Get your PC's IP
ipconfig

# Look for "IPv4 Address" under your active network
# Example: 192.168.1.100
```

#### 4. Update API Config

Edit `frontend/lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Use your PC's IP address
  static const String baseUrl = 'http://192.168.1.100:8080/partysnap';
}
```

#### 5. Run on Physical Device

```powershell
cd C:\Users\ahmed\Desktop\SOA\frontend

# Run on connected device
flutter run
```

---

## Part 4: Full Integration Testing

### Test Flow

1. **Backend Running** ✅
   - WildFly started
   - App deployed
   - APIs responding

2. **Create Test Data via Postman** ✅
   - Create a party
   - Create a guest
   - Note the IDs

3. **Test Flutter App** ✅
   - Open app on emulator/device
   - See if party list loads
   - Try to join party
   - Test camera/photo upload
   - Check if photos appear

---

## Debugging Setup

### Backend Debugging

```powershell
# Start WildFly in debug mode
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat --debug

# Debug port: 8787
# Attach IntelliJ/VS Code debugger to port 8787
```

### Flutter Debugging

```powershell
# Run in debug mode (default)
flutter run --debug

# View logs
flutter logs

# Open DevTools
flutter run
# Then press 'w' to open DevTools in browser
```

### Check Network Traffic

In Flutter DevTools:
1. Press 'w' to open DevTools
2. Go to **Network** tab
3. See all API calls
4. Check request/response

---

## Troubleshooting

### Backend Issues

**"Connection refused"**
```powershell
# Check if WildFly is running
netstat -ano | findstr :8080

# Restart WildFly if needed
```

**"404 Not Found"**
```powershell
# Redeploy
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:redeploy
```

### Flutter Issues

**"Cannot connect to backend"**

Check API URL:
- Emulator: `http://10.0.2.2:8080/partysnap`
- Physical: `http://YOUR_PC_IP:8080/partysnap`

**"No devices found"**
```powershell
# For emulator
emulator -list-avds
emulator -avd YOUR_AVD_NAME

# For physical device
adb devices
# Enable USB debugging if not showing
```

---

## Quick Test Checklist

### Backend
- [ ] WildFly downloaded and extracted
- [ ] WildFly started (`standalone.bat`)
- [ ] App deployed (`mvn wildfly:deploy`)
- [ ] Postman collection imported
- [ ] Can create party via Postman
- [ ] Can create guest via Postman
- [ ] Can upload photo via Postman
- [ ] Database has data (check with sqlcmd)

### Flutter - Emulator
- [ ] Emulator started
- [ ] API URL set to `http://10.0.2.2:8080/partysnap`
- [ ] `flutter pub get` completed
- [ ] App runs (`flutter run`)
- [ ] Can see party list
- [ ] Can interact with app

### Flutter - Physical Device
- [ ] USB debugging enabled
- [ ] Device connected (`adb devices` shows it)
- [ ] PC IP address found (`ipconfig`)
- [ ] API URL set to `http://YOUR_IP:8080/partysnap`
- [ ] App runs on device
- [ ] Can connect to backend
- [ ] All features work

---

## Minimal Setup to Start Testing

**Absolute minimum to test:**

```powershell
# 1. Download WildFly (one time)
# Extract to C:\wildfly-27.0.1.Final

# 2. Terminal 1: Start WildFly
$env:WILDFLY_HOME = "C:\wildfly-27.0.1.Final"
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat

# 3. Terminal 2: Deploy
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy

# 4. Terminal 3: Test
curl http://localhost:8080/partysnap/api/parties

# 5. Terminal 4: Run Flutter
cd C:\Users\ahmed\Desktop\SOA\frontend
flutter run
```

**That's it! You're testing locally! 🚀**

---

## Next Steps

1. **Download WildFly** (5 min)
2. **Start & Deploy** (2 min)
3. **Test APIs with Postman** (5 min)
4. **Run Flutter app** (2 min)
5. **Test full flow** (10 min)

**Total: ~25 minutes to full local testing!**
