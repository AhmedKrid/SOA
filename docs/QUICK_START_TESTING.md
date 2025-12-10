# Quick Start - Final Steps to Run Server

## ✅ What's Done

- [x] SOAP annotations fixed
- [x] Application built successfully
- [x] SQL Server JDBC driver installed in WildFly
- [x] module.xml configured

## 🚀 Start Testing Now (3 Steps)

### Step 1: Start WildFly (Terminal 1)

```powershell
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat
```

**Wait for:** `WildFly Full 27.0.1.Final started`

### Step 2: Register SQL Server Driver (Terminal 2)

```powershell
cd C:\wildfly-27.0.1.Final\bin
.\jboss-cli.bat --connect
```

**In the CLI, run:**
```
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)
:reload
exit
```

### Step 3: Deploy Application (Terminal 2)

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

**Look for:** `BUILD SUCCESS` and `Deployed "partysnap.war"`

## ✅ Test Backend

```powershell
curl http://localhost:8080/partysnap/api/parties
```

**Should return:** `[]` (empty array)

## 🧪 Test with Postman

1. Open Postman
2. Import: `C:\Users\ahmed\Desktop\SOA\PartySnap_API_Collection.json`
3. Test endpoints:
   - Create Party
   - Create Guest
   - Upload Photo

## 📱 Test Flutter

### On Emulator

```powershell
cd C:\Users\ahmed\Desktop\SOA\frontend
flutter run
```

**API URL in code:** `http://10.0.2.2:8080/partysnap`

### On Physical Device

1. Get your PC's IP: `ipconfig`
2. Update API URL to: `http://YOUR_IP:8080/partysnap`
3. Run: `flutter run`

## 🎯 Complete Test Flow

1. **Backend Running** ✅
   - WildFly started
   - Driver registered
   - App deployed

2. **Create Test Data** ✅
   - Use Postman to create party
   - Create guest
   - Note the IDs

3. **Test Flutter** ✅
   - Run on emulator/device
   - See if data loads
   - Test full flow

## ⚠️ If Deployment Still Fails

Check logs:
```powershell
Get-Content -Path "C:\wildfly-27.0.1.Final\standalone\log\server.log" -Tail 50
```

Common issues:
- **Port 8080 in use:** Stop other servers
- **Driver not found:** Rerun driver registration command
- **Database error:** Check LocalDB is running

## 📚 All Documentation

- `QUICK_START_TESTING.md` - This file
- `LOCAL_TESTING_GUIDE.md` - Complete testing guide
- `FIX_WILDFLY_DRIVER.md` - Driver setup details
- `DEPLOYMENT_ERRORS_FIXED.md` - What was fixed
- `PartySnap_API_Collection.json` - Postman collection

---

**You're ready! Start WildFly and deploy! 🚀**
