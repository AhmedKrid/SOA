# PartySnap Image Storage & Debugging Guide

## 📸 Image Storage - How It Works

Your `photos` table has **TWO fields** for storing images:

```sql
CREATE TABLE photos (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    image_url NVARCHAR(500) NOT NULL,        -- File path or URL
    base64_content NVARCHAR(MAX),            -- Base64 encoded image data
    ...
);
```

### 🎯 Two Storage Approaches

You can use **EITHER** or **BOTH** approaches:

---

## Option 1: File System Storage (Recommended for Production)

**How it works:**
1. Client uploads image
2. Backend saves image to file system
3. Database stores only the **file path** in `image_url`
4. `base64_content` is NULL or empty

**Advantages:**
- ✅ Better performance
- ✅ Smaller database size
- ✅ Easier to serve images via web server
- ✅ Can use CDN for scaling

**Where images are saved:**
```
backend/uploads/photos/
  ├── party_1/
  │   ├── photo_1234567890.jpg
  │   ├── photo_1234567891.jpg
  │   └── ...
  ├── party_2/
  │   └── ...
```

### Implementation:

Create a file upload service:

```java
// File: src/main/java/com/partysnap/service/FileStorageService.java
package com.partysnap.service;

import jakarta.enterprise.context.ApplicationScoped;
import java.io.*;
import java.nio.file.*;
import java.util.UUID;

@ApplicationScoped
public class FileStorageService {
    
    // Configure upload directory
    private static final String UPLOAD_DIR = System.getProperty("user.home") + "/partysnap-uploads/photos";
    
    public FileStorageService() {
        // Create upload directory if it doesn't exist
        try {
            Files.createDirectories(Paths.get(UPLOAD_DIR));
        } catch (IOException e) {
            throw new RuntimeException("Could not create upload directory", e);
        }
    }
    
    /**
     * Save image file to disk
     * @param imageData Base64 encoded image or byte array
     * @param partyId Party ID for organizing files
     * @return Relative path to saved file
     */
    public String saveImage(byte[] imageData, Long partyId) throws IOException {
        // Create party-specific directory
        String partyDir = UPLOAD_DIR + "/party_" + partyId;
        Files.createDirectories(Paths.get(partyDir));
        
        // Generate unique filename
        String filename = "photo_" + System.currentTimeMillis() + "_" + UUID.randomUUID() + ".jpg";
        String filePath = partyDir + "/" + filename;
        
        // Write file
        Files.write(Paths.get(filePath), imageData);
        
        // Return relative path for database
        return "/uploads/photos/party_" + partyId + "/" + filename;
    }
    
    /**
     * Save Base64 image
     */
    public String saveBase64Image(String base64Data, Long partyId) throws IOException {
        // Remove data:image/jpeg;base64, prefix if present
        String base64Image = base64Data.replaceFirst("^data:image/[^;]+;base64,", "");
        
        // Decode Base64
        byte[] imageBytes = java.util.Base64.getDecoder().decode(base64Image);
        
        return saveImage(imageBytes, partyId);
    }
    
    /**
     * Delete image file
     */
    public void deleteImage(String imageUrl) throws IOException {
        String fullPath = UPLOAD_DIR + imageUrl.replace("/uploads/photos", "");
        Files.deleteIfExists(Paths.get(fullPath));
    }
    
    /**
     * Get full file path
     */
    public String getFullPath(String imageUrl) {
        return UPLOAD_DIR + imageUrl.replace("/uploads/photos", "");
    }
}
```

Update PhotoService to use file storage:

```java
// Update PhotoService.java
@Inject
private FileStorageService fileStorageService;

@Transactional
public Photo savePhoto(Long partyId, Long guestId, Photo photo) {
    Party party = partyRepository.findById(partyId)
            .orElseThrow(() -> new IllegalArgumentException("Party not found"));

    if (guestId != null) {
        Guest guest = guestRepository.findById(guestId)
                .orElseThrow(() -> new IllegalArgumentException("Guest not found"));
        photo.setGuest(guest);
    }

    photo.setParty(party);
    
    // If base64 content provided, save to file system
    if (photo.getBase64Content() != null && !photo.getBase64Content().isEmpty()) {
        try {
            String imageUrl = fileStorageService.saveBase64Image(photo.getBase64Content(), partyId);
            photo.setImageUrl(imageUrl);
            
            // Optional: Clear base64 to save database space
            photo.setBase64Content(null);
        } catch (IOException e) {
            throw new RuntimeException("Failed to save image file", e);
        }
    }
    
    if (photo.getCapturedAt() == null) {
        photo.setCapturedAt(LocalDateTime.now());
    }

    photoRepository.save(photo);
    return photo;
}
```

Serve images via REST endpoint:

```java
// Add to PhotoResource.java
@GET
@Path("/image/{partyId}/{filename}")
@Produces("image/jpeg")
public Response getImage(@PathParam("partyId") Long partyId, 
                        @PathParam("filename") String filename) {
    try {
        String imageUrl = "/uploads/photos/party_" + partyId + "/" + filename;
        String fullPath = fileStorageService.getFullPath(imageUrl);
        
        File file = new File(fullPath);
        if (!file.exists()) {
            return Response.status(Response.Status.NOT_FOUND).build();
        }
        
        return Response.ok(file)
                .header("Content-Disposition", "inline; filename=\"" + filename + "\"")
                .build();
    } catch (Exception e) {
        return Response.status(Response.Status.INTERNAL_SERVER_ERROR).build();
    }
}
```

---

## Option 2: Database Storage (Base64)

**How it works:**
1. Client uploads image as Base64 string
2. Backend stores Base64 directly in `base64_content` column
3. `image_url` can be a placeholder or identifier

**Advantages:**
- ✅ Simple implementation
- ✅ No file system management
- ✅ Easy backup (database only)
- ✅ Good for small images or academic projects

**Disadvantages:**
- ⚠️ Larger database size
- ⚠️ Slower performance for large images
- ⚠️ Increased memory usage

**Current Implementation:**
Your current code already supports this! Just send Base64 in the request:

```json
{
  "partyId": 1,
  "guestId": 1,
  "imageUrl": "photo_placeholder.jpg",
  "base64Content": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
}
```

---

## 🎯 Recommended Hybrid Approach

**Best of both worlds:**
1. Save image to **file system** for serving
2. Store **Base64** in database as backup (optional)
3. Use `image_url` for normal operations
4. Use `base64_content` for exports/backups

---

## 🐛 How to Debug the Full Application

### Step 1: Start WildFly in Debug Mode

```powershell
# Navigate to WildFly bin directory
cd %WILDFLY_HOME%\bin

# Start in debug mode (port 8787)
standalone.bat --debug
```

You should see:
```
Listening for transport dt_socket at address: 8787
```

---

### Step 2: Attach IDE Debugger

#### **IntelliJ IDEA:**

1. **Create Debug Configuration:**
   - `Run` → `Edit Configurations...`
   - Click `+` → `Remote JVM Debug`
   - Name: `WildFly Debug`
   - Host: `localhost`
   - Port: `8787`
   - Click `OK`

2. **Set Breakpoints:**
   - Open your Java files (e.g., `PhotoService.java`, `PhotoResource.java`)
   - Click in the left margin to set breakpoints (red dot)

3. **Start Debugging:**
   - Click the Debug icon (bug) or press `Shift+F9`
   - Select `WildFly Debug`
   - You should see "Connected to the target VM"

#### **VS Code:**

1. **Create `.vscode/launch.json`:**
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

2. **Set Breakpoints:**
   - Click in the left margin of your Java files

3. **Start Debugging:**
   - Press `F5` or click Debug icon
   - Select `Debug WildFly`

---

### Step 3: Deploy Your Application

```powershell
# In a NEW terminal (keep WildFly running)
cd C:\Users\ahmed\Desktop\SOA\backend

# Deploy
mvn wildfly:deploy

# Or redeploy if already deployed
mvn wildfly:redeploy
```

---

### Step 4: Test and Debug

#### **Test Photo Upload:**

```powershell
# Test with Base64 storage
curl -X POST http://localhost:8080/partysnap/api/photos `
  -H "Content-Type: application/json" `
  -d '{
    "partyId": 1,
    "guestId": 1,
    "imageUrl": "test_photo.jpg",
    "base64Content": "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQEAYABgAAD..."
  }'
```

**When this request hits your backend:**
1. Debugger will pause at your breakpoints
2. You can inspect variables, step through code
3. Check database values in real-time

#### **Monitor Logs:**

```powershell
# Watch WildFly logs
Get-Content -Path "$env:WILDFLY_HOME\standalone\log\server.log" -Wait -Tail 50
```

#### **Check Database:**

```powershell
# Verify photo was saved
sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "SELECT id, image_url, LEN(base64_content) as base64_length, created_at FROM photos;"
```

---

### Step 5: Debug Specific Components

#### **Debug REST Endpoints:**

Set breakpoints in:
- `PhotoResource.java` line 22 (uploadPhoto method)
- `PhotoService.java` line 28 (savePhoto method)

Make request → Debugger pauses → Inspect variables

#### **Debug Database Operations:**

Enable SQL logging in `persistence.xml`:
```xml
<property name="hibernate.show_sql" value="true"/>
<property name="hibernate.format_sql" value="true"/>
```

Watch console for SQL queries:
```sql
INSERT INTO photos (image_url, base64_content, captured_at, party_id, guest_id, created_at) 
VALUES (?, ?, ?, ?, ?, ?)
```

#### **Debug SOAP Services:**

Test SOAP endpoint:
```powershell
# View WSDL
curl http://localhost:8080/partysnap/PhotoValidationService?wsdl

# Test with SoapUI or create SOAP request
```

Set breakpoints in:
- `PhotoValidationWebService.java`
- `PhotoValidationServiceImpl.java`

---

### Step 6: Frontend Debugging (Flutter)

```bash
# Run Flutter app in debug mode
cd C:\Users\ahmed\Desktop\SOA\frontend
flutter run --debug

# Update API URL for Android Emulator
# In lib/config/api_config.dart:
# baseUrl = "http://10.0.2.2:8080/partysnap"
```

**Test photo upload from Flutter:**
1. Set breakpoint in Flutter code (camera capture)
2. Set breakpoint in backend (PhotoResource.java)
3. Take photo in app
4. Watch request flow through both debuggers!

---

## 🔍 Debugging Checklist

### Backend:
- [ ] WildFly started in debug mode (`--debug`)
- [ ] IDE debugger attached (port 8787)
- [ ] Breakpoints set in key methods
- [ ] Application deployed successfully
- [ ] Logs being monitored
- [ ] SQL logging enabled

### Database:
- [ ] LocalDB running
- [ ] Database `partysnap` exists
- [ ] Tables created successfully
- [ ] Can query data via sqlcmd

### Testing:
- [ ] REST endpoints responding
- [ ] Can upload photo via curl/Postman
- [ ] Data appears in database
- [ ] Images saved (file system or Base64)

---

## 🧪 Complete Test Scenario

### 1. Create a Party
```powershell
curl -X POST http://localhost:8080/partysnap/api/parties `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Test Party",
    "hostName": "Ahmed",
    "eventDate": "2025-12-15T20:00:00"
  }'
```

### 2. Create a Guest
```powershell
curl -X POST http://localhost:8080/partysnap/api/guests `
  -H "Content-Type: application/json" `
  -d '{
    "name": "Guest 1",
    "partyId": 1
  }'
```

### 3. Upload Photo
```powershell
curl -X POST http://localhost:8080/partysnap/api/photos `
  -H "Content-Type: application/json" `
  -d '{
    "partyId": 1,
    "guestId": 1,
    "imageUrl": "test.jpg",
    "base64Content": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
  }'
```

### 4. Verify in Database
```powershell
sqlcmd -S "(localdb)\mssqllocaldb" -d partysnap -Q "
SELECT p.name as party, g.name as guest, ph.image_url, 
       LEN(ph.base64_content) as image_size, ph.created_at
FROM photos ph
JOIN parties p ON ph.party_id = p.id
LEFT JOIN guests g ON ph.guest_id = g.id;
"
```

---

## 📊 Where Images Are Stored - Summary

| Storage Method | Location | Database Field | Use Case |
|---------------|----------|----------------|----------|
| **File System** | `C:\Users\ahmed\partysnap-uploads\photos\` | `image_url` = path | Production, large images |
| **Database (Base64)** | SQL Server database | `base64_content` | Small images, simple setup |
| **Hybrid** | Both | Both fields | Best of both worlds |

**Current Setup:** Your code supports **both** methods!
- Send `base64Content` → Stored in database
- Implement `FileStorageService` → Saved to file system

---

## 🚀 Quick Start Debugging

```powershell
# Terminal 1: Start WildFly in debug mode
cd %WILDFLY_HOME%\bin
standalone.bat --debug

# Terminal 2: Deploy application
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy

# Terminal 3: Watch logs
Get-Content -Path "$env:WILDFLY_HOME\standalone\log\server.log" -Wait -Tail 50

# Terminal 4: Test API
curl http://localhost:8080/partysnap/api/parties
```

**In your IDE:**
1. Attach debugger to port 8787
2. Set breakpoints
3. Make API requests
4. Debug! 🐛

---

**You're ready to debug! 🎉**

See `DEBUGGING_GUIDE.md` for more comprehensive debugging strategies.
