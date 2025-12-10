# Running PartySnap Server & Testing with Postman

## 🚀 Step 1: Start WildFly Server

### Option A: Normal Mode (Recommended for Testing)

```powershell
# Navigate to WildFly bin directory
cd %WILDFLY_HOME%\bin

# Start WildFly
standalone.bat
```

### Option B: Debug Mode (For Debugging)

```powershell
cd %WILDFLY_HOME%\bin
standalone.bat --debug
```

**Wait for this message:**
```
WFLYSRV0025: WildFly Full 27.x.x (WildFly Core x.x.x) started in XXXXms
```

Server is now running on: **http://localhost:8080**

---

## 📦 Step 2: Deploy Your Application

**Open a NEW terminal** (keep WildFly running):

```powershell
# Navigate to backend directory
cd C:\Users\ahmed\Desktop\SOA\backend

# Deploy to WildFly
mvn wildfly:deploy
```

**Look for:**
```
[INFO] BUILD SUCCESS
```

**In WildFly console, look for:**
```
Deployed "partysnap.war"
Bound data source [java:/PartySnapDS]
```

---

## ✅ Step 3: Verify Server is Running

```powershell
# Test if server is responding
curl http://localhost:8080/partysnap/api/parties

# Should return: [] (empty array) or list of parties
```

---

## 🧪 Step 4: Test with Postman

### Install Postman (if not installed)

Download from: https://www.postman.com/downloads/

### Import Collection

I've created a Postman collection for you:
- File: `PartySnap_API_Collection.json`
- Import it in Postman: File → Import → Select the JSON file

---

## 📋 API Endpoints to Test

### Base URL
```
http://localhost:8080/partysnap
```

---

## 🎯 Test Sequence (Follow This Order)

### 1️⃣ **Create a Party**

**Endpoint:** `POST /api/parties`

**Request:**
```json
{
  "name": "Ahmed's Birthday Party",
  "hostName": "Ahmed",
  "eventDate": "2025-12-15T20:00:00"
}
```

**Headers:**
```
Content-Type: application/json
```

**Expected Response (201 Created):**
```json
{
  "id": 1,
  "name": "Ahmed's Birthday Party",
  "hostName": "Ahmed",
  "eventDate": "2025-12-15T20:00:00",
  "qrCode": "...",
  "createdAt": "2025-12-10T06:25:00"
}
```

**Copy the `id` value (e.g., 1) - you'll need it!**

---

### 2️⃣ **Get All Parties**

**Endpoint:** `GET /api/parties`

**Expected Response (200 OK):**
```json
[
  {
    "id": 1,
    "name": "Ahmed's Birthday Party",
    "hostName": "Ahmed",
    "eventDate": "2025-12-15T20:00:00",
    ...
  }
]
```

---

### 3️⃣ **Get Party by ID**

**Endpoint:** `GET /api/parties/1`

**Expected Response (200 OK):**
```json
{
  "id": 1,
  "name": "Ahmed's Birthday Party",
  ...
}
```

---

### 4️⃣ **Create a Guest**

**Endpoint:** `POST /api/guests`

**Request:**
```json
{
  "name": "John Doe",
  "partyId": 1
}
```

**Expected Response (201 Created):**
```json
{
  "id": 1,
  "name": "John Doe",
  "partyId": 1,
  "createdAt": "2025-12-10T06:26:00"
}
```

---

### 5️⃣ **Get Guests for Party**

**Endpoint:** `GET /api/guests/party/1`

**Expected Response (200 OK):**
```json
[
  {
    "id": 1,
    "name": "John Doe",
    "partyId": 1
  }
]
```

---

### 6️⃣ **Upload a Photo (Base64)**

**Endpoint:** `POST /api/photos`

**Request:**
```json
{
  "partyId": 1,
  "guestId": 1,
  "imageUrl": "test_photo.jpg",
  "base64Content": "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAAIBAQIBAQICAgICAgICAwUDAwMDAwYEBAMFBwYHBwcGBwcICQsJCAgKCAcHCg0KCgsMDAwMBwkODw0MDgsMDAz/2wBDAQICAgMDAwYDAwYMCAcIDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAz/wAARCAABAAEDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlbaWmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD9/KKKKAP/2Q=="
}
```

**Expected Response (200 OK):**
```json
{
  "id": 1,
  "imageUrl": "test_photo.jpg",
  "capturedAt": "2025-12-10T06:27:00",
  "partyId": 1,
  "guestId": 1
}
```

---

### 7️⃣ **Get Photos for Party**

**Endpoint:** `GET /api/photos/party/1`

**Expected Response (200 OK):**
```json
[
  {
    "id": 1,
    "imageUrl": "test_photo.jpg",
    "capturedAt": "2025-12-10T06:27:00",
    "partyId": 1,
    "guestId": 1
  }
]
```

---

### 8️⃣ **Test SOAP Service (QR Code)**

**Endpoint:** `GET /partysnap/QRCodeService?wsdl`

**Expected:** XML WSDL definition

---

## 🔍 Verify in Database

After each test, verify data in SQL Server:

```powershell
# Check parties
sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "SELECT * FROM parties;"

# Check guests
sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "SELECT * FROM guests;"

# Check photos
sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "SELECT id, image_url, party_id, guest_id, LEN(base64_content) as image_size FROM photos;"
```

---

## ⚠️ Troubleshooting

### Issue: "Connection refused" or "Cannot connect"

**Solution:**
1. Check WildFly is running: Look for "WildFly Full started"
2. Check port 8080 is not in use:
   ```powershell
   netstat -ano | findstr :8080
   ```

### Issue: "404 Not Found"

**Solution:**
1. Verify deployment succeeded: `mvn wildfly:deploy`
2. Check WildFly logs for errors:
   ```powershell
   Get-Content -Path "$env:WILDFLY_HOME\standalone\log\server.log" -Tail 50
   ```

### Issue: "500 Internal Server Error"

**Solution:**
1. Check WildFly logs for stack trace
2. Verify database connection:
   ```powershell
   sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "SELECT @@VERSION;"
   ```

### Issue: "Data source not found"

**Solution:**
1. Check `partysnap-ds.xml` is in `WEB-INF` folder
2. Redeploy: `mvn wildfly:redeploy`
3. Check logs for "Bound data source [java:/PartySnapDS]"

---

## 📊 Quick Test Script (PowerShell)

Save this as `test-api.ps1`:

```powershell
# Base URL
$baseUrl = "http://localhost:8080/partysnap/api"

# Test 1: Create Party
Write-Host "Creating party..." -ForegroundColor Green
$party = Invoke-RestMethod -Uri "$baseUrl/parties" -Method Post -ContentType "application/json" -Body '{
  "name": "Test Party",
  "hostName": "Ahmed",
  "eventDate": "2025-12-15T20:00:00"
}'
Write-Host "Party created with ID: $($party.id)" -ForegroundColor Yellow

# Test 2: Get Parties
Write-Host "`nGetting all parties..." -ForegroundColor Green
$parties = Invoke-RestMethod -Uri "$baseUrl/parties" -Method Get
Write-Host "Found $($parties.Count) parties" -ForegroundColor Yellow

# Test 3: Create Guest
Write-Host "`nCreating guest..." -ForegroundColor Green
$guest = Invoke-RestMethod -Uri "$baseUrl/guests" -Method Post -ContentType "application/json" -Body "{
  `"name`": `"John Doe`",
  `"partyId`": $($party.id)
}"
Write-Host "Guest created with ID: $($guest.id)" -ForegroundColor Yellow

Write-Host "`nAll tests passed! ✅" -ForegroundColor Green
```

Run it:
```powershell
.\test-api.ps1
```

---

## 🎯 Complete Testing Checklist

- [ ] WildFly started successfully
- [ ] Application deployed (partysnap.war)
- [ ] DataSource bound (check logs)
- [ ] Can access: http://localhost:8080/partysnap/api/parties
- [ ] Created party via Postman
- [ ] Created guest via Postman
- [ ] Uploaded photo via Postman
- [ ] Retrieved data via GET requests
- [ ] Verified data in SQL Server
- [ ] SOAP WSDL accessible

---

## 📚 Postman Tips

### Save Requests
- Organize in folders: Parties, Guests, Photos
- Save responses as examples
- Use environment variables for base URL

### Environment Variables
Create environment with:
- `baseUrl`: `http://localhost:8080/partysnap`
- `partyId`: `1` (update after creating party)
- `guestId`: `1` (update after creating guest)

Use in requests: `{{baseUrl}}/api/parties/{{partyId}}`

---

**You're ready to test! 🚀**

Start WildFly, deploy, and test with Postman!
