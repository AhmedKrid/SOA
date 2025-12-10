# SQL Server Configuration Guide for PartySnap

This guide covers setting up SQL Server for the PartySnap backend application.

---

## 🗄️ SQL Server Setup

### Option 1: Local SQL Server

#### 1. Install SQL Server

Download and install:
- **SQL Server 2019/2022 Express** (Free): https://www.microsoft.com/en-us/sql-server/sql-server-downloads
- **SQL Server Management Studio (SSMS)**: https://aka.ms/ssmsfullsetup

#### 2. Enable SQL Server Authentication

1. Open **SQL Server Management Studio (SSMS)**
2. Connect to your server (usually `localhost` or `.\SQLEXPRESS`)
3. Right-click server → **Properties** → **Security**
4. Select **SQL Server and Windows Authentication mode**
5. Click **OK** and restart SQL Server

#### 3. Enable TCP/IP Protocol

1. Open **SQL Server Configuration Manager**
2. Expand **SQL Server Network Configuration**
3. Click **Protocols for MSSQLSERVER** (or your instance name)
4. Right-click **TCP/IP** → **Enable**
5. Right-click **TCP/IP** → **Properties** → **IP Addresses** tab
6. Scroll to **IPAll** section
7. Set **TCP Port** to `1433`
8. Click **OK** and restart SQL Server

#### 4. Create Database and User

```sql
-- Connect to SQL Server using SSMS or sqlcmd

-- Create database
CREATE DATABASE partysnap;
GO

-- Use the database
USE partysnap;
GO

-- Create login (server-level)
CREATE LOGIN partysnap_user WITH PASSWORD = 'YourStrong@Password123';
GO

-- Create user (database-level)
CREATE USER partysnap_user FOR LOGIN partysnap_user;
GO

-- Grant permissions
ALTER ROLE db_owner ADD MEMBER partysnap_user;
GO

-- Or grant specific permissions:
-- GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO partysnap_user;
-- GO
```

#### 5. Run Schema Script

```bash
# Using sqlcmd (command line)
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -i src\main\resources\sql\schema.sql

# Or use SSMS:
# 1. Open SSMS
# 2. Connect to your server
# 3. File → Open → File → Select schema.sql
# 4. Execute (F5)
```

---

### Option 2: Azure SQL Database

#### 1. Create Azure SQL Database

```bash
# Using Azure CLI
az login

# Create resource group
az group create --name partysnap-rg --location eastus

# Create SQL Server
az sql server create \
  --name partysnap-server \
  --resource-group partysnap-rg \
  --location eastus \
  --admin-user sqladmin \
  --admin-password YourStrong@Password123

# Configure firewall (allow Azure services)
az sql server firewall-rule create \
  --resource-group partysnap-rg \
  --server partysnap-server \
  --name AllowAzureServices \
  --start-ip-address 0.0.0.0 \
  --end-ip-address 0.0.0.0

# Allow your IP
az sql server firewall-rule create \
  --resource-group partysnap-rg \
  --server partysnap-server \
  --name AllowMyIP \
  --start-ip-address YOUR_IP \
  --end-ip-address YOUR_IP

# Create database
az sql db create \
  --resource-group partysnap-rg \
  --server partysnap-server \
  --name partysnap \
  --service-objective S0
```

#### 2. Get Connection String

```bash
az sql db show-connection-string \
  --client jdbc \
  --name partysnap \
  --server partysnap-server
```

#### 3. Update Configuration

Edit `partysnap-ds.xml`:
```xml
<!-- Uncomment and update the Azure SQL connection URL -->
<connection-url>jdbc:sqlserver://partysnap-server.database.windows.net:1433;database=partysnap;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30</connection-url>

<security>
    <user-name>sqladmin@partysnap-server</user-name>
    <password>YourStrong@Password123</password>
</security>
```

---

## 📝 Update Configuration Files

### 1. DataSource Configuration

**File:** `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`

✅ **Already updated for SQL Server!**

Update these values:

```xml
<!-- For Local SQL Server -->
<connection-url>jdbc:sqlserver://localhost:1433;databaseName=partysnap;encrypt=true;trustServerCertificate=true</connection-url>

<security>
    <user-name>sa</user-name>
    <!-- Or use: partysnap_user -->
    <password>YourStrong@Password</password>
</security>
```

```xml
<!-- For Azure SQL Database -->
<connection-url>jdbc:sqlserver://yourserver.database.windows.net:1433;database=partysnap;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30</connection-url>

<security>
    <user-name>sqladmin@yourserver</user-name>
    <password>YourStrong@Password123</password>
</security>
```

### 2. Persistence Configuration

**File:** `backend/src/main/resources/META-INF/persistence.xml`

✅ **Already updated to use SQLServerDialect!**

Current configuration:
```xml
<property name="hibernate.dialect" value="org.hibernate.dialect.SQLServerDialect"/>
```

---

## 🔧 WildFly SQL Server Driver Setup

The SQL Server JDBC driver is already included in your `pom.xml`, but you need to configure it in WildFly.

### Method 1: Automatic (Using partysnap-ds.xml)

✅ **This is already configured!** The driver will be deployed with your application.

Just make sure the SQL Server JDBC driver is in your Maven dependencies (already in `pom.xml`):
```xml
<dependency>
    <groupId>com.microsoft.sqlserver</groupId>
    <artifactId>mssql-jdbc</artifactId>
    <version>12.4.2.jre11</version>
</dependency>
```

### Method 2: Manual WildFly Configuration

If you want to configure the driver manually in WildFly:

```bash
# Start WildFly CLI
cd %WILDFLY_HOME%\bin
jboss-cli.bat --connect

# Add SQL Server driver module
module add --name=com.microsoft.sqlserver \
  --resources=C:\path\to\mssql-jdbc-12.4.2.jre11.jar \
  --dependencies=javax.api,javax.transaction.api

# Register the driver
/subsystem=datasources/jdbc-driver=sqlserver:add(\
  driver-name=sqlserver,\
  driver-module-name=com.microsoft.sqlserver,\
  driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver\
)
```

---

## 🧪 Test Connection

### Using sqlcmd (Command Line)

```bash
# Test local SQL Server
sqlcmd -S localhost -U sa -P YourPassword -Q "SELECT @@VERSION"

# Test specific database
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -Q "SELECT DB_NAME()"

# Test Azure SQL
sqlcmd -S yourserver.database.windows.net -d partysnap -U sqladmin -P YourPassword -Q "SELECT @@VERSION"
```

### Using SSMS

1. Open SQL Server Management Studio
2. Connect to your server
3. Expand **Databases** → **partysnap**
4. Right-click → **New Query**
5. Run:
   ```sql
   SELECT @@VERSION;
   SELECT DB_NAME();
   EXEC sp_tables;
   ```

### Test from WildFly

After deploying your application:

```bash
# Start WildFly CLI
jboss-cli.bat --connect

# Test DataSource connection
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
```

Expected output:
```
{
    "outcome" => "success",
    "result" => true
}
```

---

## 📊 SQL Server vs MySQL Schema Differences

If your `schema.sql` was written for MySQL, you may need to adjust it for SQL Server:

### Common Changes Needed:

1. **AUTO_INCREMENT → IDENTITY**
   ```sql
   -- MySQL
   id BIGINT AUTO_INCREMENT PRIMARY KEY
   
   -- SQL Server
   id BIGINT IDENTITY(1,1) PRIMARY KEY
   ```

2. **DATETIME → DATETIME2**
   ```sql
   -- MySQL
   created_at DATETIME DEFAULT CURRENT_TIMESTAMP
   
   -- SQL Server
   created_at DATETIME2 DEFAULT GETDATE()
   ```

3. **BOOLEAN → BIT**
   ```sql
   -- MySQL
   is_active BOOLEAN DEFAULT TRUE
   
   -- SQL Server
   is_active BIT DEFAULT 1
   ```

4. **TEXT → VARCHAR(MAX) or NVARCHAR(MAX)**
   ```sql
   -- MySQL
   description TEXT
   
   -- SQL Server
   description NVARCHAR(MAX)
   ```

5. **BLOB → VARBINARY(MAX)**
   ```sql
   -- MySQL
   photo_data BLOB
   
   -- SQL Server
   photo_data VARBINARY(MAX)
   ```

6. **Backticks → Square Brackets**
   ```sql
   -- MySQL
   `table_name`
   
   -- SQL Server
   [table_name]
   ```

---

## 🚀 Deploy and Verify

### 1. Build the Application

```bash
cd backend
mvn clean package
```

### 2. Deploy to WildFly

```bash
mvn wildfly:deploy
```

### 3. Check Logs

```bash
# Watch WildFly logs
tail -f %WILDFLY_HOME%\standalone\log\server.log
```

Look for:
- ✅ `Bound data source [java:/PartySnapDS]`
- ✅ `Using dialect: org.hibernate.dialect.SQLServerDialect`
- ✅ `HHH000400: Using dialect: org.hibernate.dialect.SQLServerDialect`

### 4. Verify Database Connection

```sql
-- In SSMS or sqlcmd
USE partysnap;
GO

-- Check if tables were created/validated
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO
```

---

## ⚠️ Common Issues

### Issue: "Login failed for user"
**Solution:**
1. Verify SQL Server authentication is enabled
2. Check username/password in `partysnap-ds.xml`
3. Ensure user has permissions on the database

### Issue: "Cannot open database"
**Solution:**
```sql
-- Create database if it doesn't exist
CREATE DATABASE partysnap;
GO
```

### Issue: "TCP/IP connection failed"
**Solution:**
1. Enable TCP/IP in SQL Server Configuration Manager
2. Set port to 1433
3. Restart SQL Server
4. Check firewall allows port 1433

### Issue: "Driver not found"
**Solution:**
Verify `mssql-jdbc` is in your `pom.xml`:
```xml
<dependency>
    <groupId>com.microsoft.sqlserver</groupId>
    <artifactId>mssql-jdbc</artifactId>
    <version>12.4.2.jre11</version>
</dependency>
```

### Issue: Azure SQL - "Client IP not allowed"
**Solution:**
```bash
# Add your IP to firewall rules
az sql server firewall-rule create \
  --resource-group partysnap-rg \
  --server partysnap-server \
  --name AllowMyIP \
  --start-ip-address YOUR_IP \
  --end-ip-address YOUR_IP
```

---

## 🎯 Quick Setup Checklist

### Local SQL Server:
- [ ] Install SQL Server Express
- [ ] Install SSMS
- [ ] Enable SQL Server Authentication
- [ ] Enable TCP/IP on port 1433
- [ ] Create database: `CREATE DATABASE partysnap;`
- [ ] Create user with password
- [ ] Run schema script
- [ ] Update `partysnap-ds.xml` with credentials
- [ ] Build: `mvn clean package`
- [ ] Deploy: `mvn wildfly:deploy`
- [ ] Verify in logs

### Azure SQL:
- [ ] Create Azure SQL Database
- [ ] Configure firewall rules
- [ ] Get connection string
- [ ] Update `partysnap-ds.xml` with Azure connection
- [ ] Run schema script via SSMS or sqlcmd
- [ ] Build: `mvn clean package`
- [ ] Deploy: `mvn wildfly:deploy`
- [ ] Verify in logs

---

## 📞 Useful Commands

```bash
# SQL Server Service Management (Windows)
net start MSSQLSERVER
net stop MSSQLSERVER
net restart MSSQLSERVER

# Check SQL Server is running
sqlcmd -S localhost -Q "SELECT @@SERVERNAME, @@VERSION"

# List databases
sqlcmd -S localhost -U sa -P YourPassword -Q "SELECT name FROM sys.databases"

# Check active connections
sqlcmd -S localhost -d partysnap -U sa -P YourPassword -Q "SELECT DB_NAME(dbid) as DBName, COUNT(dbid) as NumberOfConnections FROM sys.sysprocesses WHERE dbid > 0 GROUP BY dbid"
```

---

**Your configuration is now ready for SQL Server! 🎉**

Just update the credentials in `partysnap-ds.xml` and deploy!
