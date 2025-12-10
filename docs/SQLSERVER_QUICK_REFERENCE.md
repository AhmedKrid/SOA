# SQL Server Quick Reference for PartySnap

## ✅ What I've Updated

### 1. DataSource Configuration
**File:** `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`
- ✅ Changed driver from `mysql` to `sqlserver`
- ✅ Updated connection URL format for SQL Server
- ✅ Changed validation classes to SQL Server-specific
- ✅ Updated default credentials to `sa` / `YourStrong@Password`

### 2. Hibernate Dialect
**File:** `backend/src/main/resources/META-INF/persistence.xml`
- ✅ Changed from `MySQLDialect` to `SQLServerDialect`

### 3. Database Schema
**File:** `backend/src/main/resources/sql/schema-sqlserver.sql`
- ✅ Created SQL Server-compatible schema
- ✅ Changed `AUTO_INCREMENT` → `IDENTITY(1,1)`
- ✅ Changed `VARCHAR` → `NVARCHAR`
- ✅ Changed `DATETIME` → `DATETIME2`
- ✅ Changed `TEXT` → `NVARCHAR(MAX)`
- ✅ Added triggers for `updated_at` columns

---

## 🎯 What You Need to Do

### Step 1: Update Credentials
Edit `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`:

```xml
<!-- Lines 15-16: Update connection URL -->
<connection-url>jdbc:sqlserver://localhost:1433;databaseName=partysnap;encrypt=true;trustServerCertificate=true</connection-url>

<!-- Lines 25-26: Update username and password -->
<user-name>sa</user-name>
<password>YOUR_ACTUAL_PASSWORD</password>
```

### Step 2: Create Database
```sql
-- In SSMS or sqlcmd
CREATE DATABASE partysnap;
GO
```

### Step 3: Run Schema
```bash
# Using sqlcmd
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -i src\main\resources\sql\schema-sqlserver.sql

# Or open in SSMS and execute (F5)
```

### Step 4: Build and Deploy
```bash
mvn clean package
mvn wildfly:deploy
```

---

## 🔧 Connection URL Formats

### Local SQL Server (Default Instance)
```xml
<connection-url>jdbc:sqlserver://localhost:1433;databaseName=partysnap;encrypt=true;trustServerCertificate=true</connection-url>
```

### Local SQL Server (Named Instance)
```xml
<connection-url>jdbc:sqlserver://localhost\SQLEXPRESS;databaseName=partysnap;encrypt=true;trustServerCertificate=true</connection-url>
```

### Azure SQL Database
```xml
<connection-url>jdbc:sqlserver://yourserver.database.windows.net:1433;database=partysnap;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30</connection-url>

<!-- Username format for Azure -->
<user-name>yourusername@yourserver</user-name>
```

### Remote SQL Server
```xml
<connection-url>jdbc:sqlserver://192.168.1.100:1433;databaseName=partysnap;encrypt=true;trustServerCertificate=true</connection-url>
```

---

## 🗄️ Quick SQL Server Commands

### Create Database and User
```sql
-- Create database
CREATE DATABASE partysnap;
GO

-- Create login
CREATE LOGIN partysnap_user WITH PASSWORD = 'YourStrong@Password123';
GO

-- Use database
USE partysnap;
GO

-- Create user
CREATE USER partysnap_user FOR LOGIN partysnap_user;
GO

-- Grant permissions
ALTER ROLE db_owner ADD MEMBER partysnap_user;
GO
```

### Verify Setup
```sql
-- Check database exists
SELECT name FROM sys.databases WHERE name = 'partysnap';
GO

-- Check tables
USE partysnap;
GO
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE';
GO

-- Check data
SELECT * FROM parties;
SELECT * FROM guests;
SELECT * FROM photos;
GO
```

---

## 🧪 Test Connection

### From Command Line
```bash
# Test connection
sqlcmd -S localhost -U sa -P YourPassword -Q "SELECT @@VERSION"

# Test database
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -Q "SELECT DB_NAME()"
```

### From WildFly
```bash
# Start WildFly CLI
cd %WILDFLY_HOME%\bin
jboss-cli.bat --connect

# Test DataSource
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
```

---

## 📁 Files Modified

| File | What Changed |
|------|--------------|
| `partysnap-ds.xml` | Driver, connection URL, validation classes |
| `persistence.xml` | Hibernate dialect |
| `schema-sqlserver.sql` | New SQL Server-compatible schema |

---

## ⚠️ Common Issues

### "Login failed for user 'sa'"
- Enable SQL Server Authentication in SSMS
- Verify password is correct
- Restart SQL Server after enabling authentication

### "Cannot open database 'partysnap'"
- Run: `CREATE DATABASE partysnap;`

### "TCP/IP connection failed"
- Enable TCP/IP in SQL Server Configuration Manager
- Set port to 1433
- Restart SQL Server service

### "Driver not found"
- Already in `pom.xml` - just rebuild: `mvn clean package`

---

## 📚 Documentation Files

- **`SQLSERVER_SETUP.md`** - Complete SQL Server setup guide
- **`DATABASE_CONFIGURATION.md`** - General database configuration
- **`DEBUGGING_GUIDE.md`** - Full debugging guide

---

## ✅ Checklist

- [ ] Update `partysnap-ds.xml` with your credentials
- [ ] Create database: `CREATE DATABASE partysnap;`
- [ ] Run schema: `schema-sqlserver.sql`
- [ ] Build: `mvn clean package`
- [ ] Deploy: `mvn wildfly:deploy`
- [ ] Check logs for "Bound data source [java:/PartySnapDS]"
- [ ] Verify tables created in SSMS

---

**You're all set for SQL Server! 🚀**
