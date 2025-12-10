# Simple Server Setup - Download WildFly

## Quick Solution: Download WildFly

Since `mvn wildfly:run` is failing, you need to download WildFly manually.

### Step 1: Download WildFly

**Download Link:** https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip

Or visit: https://www.wildfly.org/downloads/

### Step 2: Extract

Extract the ZIP file to: `C:\wildfly-27.0.1.Final`

### Step 3: Start WildFly

```powershell
# Set environment variable
$env:WILDFLY_HOME = "C:\wildfly-27.0.1.Final"

# Start WildFly
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat
```

**Wait for:** `WildFly Full 27.0.1.Final (WildFly Core 19.0.1.Final) started`

### Step 4: Deploy Your Application

**Open a NEW terminal:**

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

**Look for:** `BUILD SUCCESS` and `Deployed "partysnap.war"`

### Step 5: Test

```powershell
curl http://localhost:8080/partysnap/api/parties
```

---

## Alternative: Use Payara Server

If WildFly doesn't work, you can use Payara instead:

**Download:** https://www.payara.fish/downloads/payara-platform-community-edition/

---

## Quick Commands After Setup

```powershell
# Terminal 1: Start WildFly
$env:WILDFLY_HOME = "C:\wildfly-27.0.1.Final"
cd $env:WILDFLY_HOME\bin
.\standalone.bat

# Terminal 2: Deploy
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy

# Test
curl http://localhost:8080/partysnap/api/parties
```

---

**Download WildFly now and follow the steps above!**
