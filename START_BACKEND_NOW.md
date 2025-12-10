# Backend Testing - Step by Step

## Current Status
- ✅ Application built successfully
- ✅ SQL Server driver installed in WildFly
- ✅ LocalDB started
- ❌ WildFly not running
- ❌ DataSource not configured

## Next Steps

### Step 1: Start WildFly

Open a **NEW PowerShell terminal** and run:

```powershell
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat
```

**Wait for:** `WildFly Full 27.0.1.Final started in XXXXms`

**Keep this terminal open!**

---

### Step 2: Configure Database (New Terminal)

Open **ANOTHER PowerShell terminal** and run:

```powershell
cd C:\wildfly-27.0.1.Final\bin
.\jboss-cli.bat --connect
```

**Copy and paste these commands ONE BY ONE:**

```
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)

data-source add --name=PartySnapDS --jndi-name=java:/PartySnapDS --driver-name=sqlserver --connection-url="jdbc:sqlserver://localhost;instanceName=MSSQLLOCALDB;databaseName=partysnap;integratedSecurity=true;encrypt=true;trustServerCertificate=true" --enabled=true

/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool

:reload

exit
```

---

### Step 3: Deploy Application

In the same terminal:

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

**Look for:** `BUILD SUCCESS`

---

### Step 4: Test APIs

```powershell
curl http://localhost:8080/partysnap/api/parties
```

**Should return:** `[]`

---

## Quick Commands

```powershell
# Terminal 1: Start WildFly
cd C:\wildfly-27.0.1.Final\bin
.\standalone.bat

# Terminal 2: Configure & Deploy
cd C:\wildfly-27.0.1.Final\bin
.\jboss-cli.bat --connect
# Run the commands above
# Then:
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy

# Terminal 3: Test
curl http://localhost:8080/partysnap/api/parties
```

---

**Start with Terminal 1 - Start WildFly now!**
