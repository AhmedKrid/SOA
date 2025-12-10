# Quick Answer: Image Storage & Debugging

## 📸 Where Images Get Saved

Your database has **TWO columns** for images:

```sql
image_url NVARCHAR(500)      -- File path or URL
base64_content NVARCHAR(MAX) -- Base64 encoded image
```

### Current Behavior:
✅ **Database stores the URL** in `image_url`  
✅ **Actual image data** can be stored in `base64_content`

---

## 🎯 Two Options for You:

### Option 1: Store in Database (Current - Simple)
**What happens:**
- Client sends Base64 image
- Backend saves Base64 string in `base64_content` column
- `image_url` is just a reference name

**Pros:** Simple, no file management  
**Cons:** Large database, slower for big images

**Already working!** Just send:
```json
{
  "partyId": 1,
  "imageUrl": "photo.jpg",
  "base64Content": "data:image/jpeg;base64,/9j/4AAQ..."
}
```

---

### Option 2: Store in File System (Recommended)
**What happens:**
- Client sends Base64 image
- Backend saves actual file to disk: `C:\Users\ahmed\partysnap-uploads\photos\party_1\photo_123.jpg`
- Database stores only the path: `/uploads/photos/party_1/photo_123.jpg`

**Pros:** Better performance, smaller database  
**Cons:** Need to manage files

**I created `FileStorageService.java` for you!**

Location: `backend/src/main/java/com/partysnap/service/FileStorageService.java`

Images will be saved to:
```
C:\Users\ahmed\partysnap-uploads\photos\
  ├── party_1\
  │   ├── photo_1234567890_uuid.jpg
  │   └── photo_1234567891_uuid.jpg
  └── party_2\
      └── ...
```

---

## 🐛 How to Debug the Application

### Quick Steps:

**1. Start WildFly in Debug Mode:**
```powershell
cd %WILDFLY_HOME%\bin
standalone.bat --debug
```

**2. Attach Debugger in IntelliJ:**
- Run → Edit Configurations → + → Remote JVM Debug
- Host: `localhost`, Port: `8787`
- Click Debug (Shift+F9)

**3. Set Breakpoints:**
- Open `PhotoService.java`
- Click left margin on line 28 (savePhoto method)

**4. Deploy:**
```powershell
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

**5. Test:**
```powershell
curl -X POST http://localhost:8080/partysnap/api/photos `
  -H "Content-Type: application/json" `
  -d '{"partyId":1,"imageUrl":"test.jpg","base64Content":"..."}'
```

**Debugger will pause at your breakpoint!** 🎉

---

## 📚 Full Documentation

- **`IMAGE_STORAGE_AND_DEBUGGING.md`** - Complete guide (image storage + debugging)
- **`DEBUGGING_GUIDE.md`** - Full debugging strategies
- **`SETUP_COMPLETE.md`** - Deployment checklist

---

## ✅ What You Have Now

- [x] Database configured for SQL Server LocalDB
- [x] Schema created with `photos` table
- [x] Two storage options available:
  - Database (Base64) - Already working
  - File System - Service created, ready to use
- [x] Application built and ready to deploy
- [x] Debug configuration ready (port 8787)

---

## 🚀 Next Steps

1. **Deploy and debug:**
   ```powershell
   # Start WildFly in debug mode
   cd %WILDFLY_HOME%\bin
   standalone.bat --debug
   
   # Deploy
   cd C:\Users\ahmed\Desktop\SOA\backend
   mvn wildfly:deploy
   ```

2. **Attach debugger** in your IDE (port 8787)

3. **Test photo upload** and watch it in the debugger!

---

**You're all set! 🎉**
