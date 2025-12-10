# Database Configuration Guide for PartySnap

This guide explains where and how to configure your database connection for the PartySnap backend.

---

## 📍 Where to Put Database Configuration

You have **TWO OPTIONS** for configuring the database:

### ✅ **Option 1: Application-Level DataSource (RECOMMENDED for Development)**

**File Location:** `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`

✅ **Advantages:**
- Deploys automatically with your application
- No manual WildFly configuration needed
- Easy to version control
- Portable across environments

**I've already created this file for you!** Just update the credentials.

#### Configuration Steps:

1. **Open the file:** `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`

2. **Update these lines with your database details:**
   ```xml
   <!-- Line 14: Database URL -->
   <connection-url>jdbc:mysql://localhost:3306/partysnap?useSSL=false&amp;serverTimezone=UTC</connection-url>
   
   <!-- Lines 21-22: Database credentials -->
   <user-name>root</user-name>
   <password>yourpassword</password>
   ```

3. **Common Database URLs:**
   ```xml
   <!-- Local MySQL -->
   <connection-url>jdbc:mysql://localhost:3306/partysnap?useSSL=false&amp;serverTimezone=UTC</connection-url>
   
   <!-- MySQL on specific host -->
   <connection-url>jdbc:mysql://192.168.1.100:3306/partysnap?useSSL=false&amp;serverTimezone=UTC</connection-url>
   
   <!-- Azure SQL Database -->
   <connection-url>jdbc:sqlserver://yourserver.database.windows.net:1433;database=partysnap;encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;</connection-url>
   ```

4. **Deploy your application:**
   ```bash
   mvn clean package wildfly:deploy
   ```
   
   The DataSource will be automatically configured when your app deploys!

---

### 🔧 **Option 2: WildFly Server-Level DataSource (For Production)**

**Configuration Location:** WildFly Server Configuration

This approach configures the DataSource directly in WildFly, separate from your application.

#### Method A: Using WildFly CLI (Command Line)

1. **Start WildFly:**
   ```bash
   cd %WILDFLY_HOME%\bin
   standalone.bat
   ```

2. **Open WildFly CLI in a new terminal:**
   ```bash
   cd %WILDFLY_HOME%\bin
   jboss-cli.bat --connect
   ```

3. **Add MySQL Driver Module (if not already added):**
   ```bash
   module add --name=com.mysql --resources=C:\path\to\mysql-connector-j-8.2.0.jar --dependencies=javax.api,javax.transaction.api
   ```

4. **Register the Driver:**
   ```bash
   /subsystem=datasources/jdbc-driver=mysql:add(driver-name=mysql,driver-module-name=com.mysql,driver-class-name=com.mysql.cj.jdbc.Driver)
   ```

5. **Create the DataSource:**
   ```bash
   data-source add --name=PartySnapDS \
     --jndi-name=java:/PartySnapDS \
     --driver-name=mysql \
     --connection-url=jdbc:mysql://localhost:3306/partysnap?useSSL=false&serverTimezone=UTC \
     --user-name=root \
     --password=yourpassword \
     --min-pool-size=5 \
     --max-pool-size=20 \
     --enabled=true
   ```

6. **Test the connection:**
   ```bash
   /subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
   ```

   You should see: `"outcome" => "success"`

#### Method B: Using WildFly Admin Console (GUI)

1. **Start WildFly:**
   ```bash
   cd %WILDFLY_HOME%\bin
   standalone.bat
   ```

2. **Open Admin Console:**
   - URL: http://localhost:9990
   - Create admin user if needed:
     ```bash
     cd %WILDFLY_HOME%\bin
     add-user.bat
     ```

3. **Navigate to DataSources:**
   - Click **Configuration** → **Subsystems** → **Datasources & Drivers** → **Datasources**

4. **Add New DataSource:**
   - Click **Add (+)** button
   - Select **MySQL** (or custom if not listed)
   - Fill in the details:
     - **Name:** PartySnapDS
     - **JNDI Name:** java:/PartySnapDS
     - **Driver:** mysql
     - **Connection URL:** `jdbc:mysql://localhost:3306/partysnap?useSSL=false&serverTimezone=UTC`
     - **Username:** root
     - **Password:** yourpassword

5. **Test Connection** and **Enable** the DataSource

#### Method C: Edit standalone.xml Directly

**File:** `%WILDFLY_HOME%\standalone\configuration\standalone.xml`

1. **Stop WildFly** (important!)

2. **Find the `<datasources>` section** (around line 150-200)

3. **Add this inside `<datasources>` tag:**
   ```xml
   <datasource jndi-name="java:/PartySnapDS" 
               pool-name="PartySnapDS" 
               enabled="true">
       <connection-url>jdbc:mysql://localhost:3306/partysnap?useSSL=false&amp;serverTimezone=UTC</connection-url>
       <driver>mysql</driver>
       <security>
           <user-name>root</user-name>
           <password>yourpassword</password>
       </security>
       <pool>
           <min-pool-size>5</min-pool-size>
           <max-pool-size>20</max-pool-size>
       </pool>
   </datasource>
   ```

4. **Find the `<drivers>` section** and add:
   ```xml
   <driver name="mysql" module="com.mysql">
       <driver-class>com.mysql.cj.jdbc.Driver</driver-class>
   </driver>
   ```

5. **Start WildFly**

---

## 🗄️ Database Setup

Before configuring the DataSource, ensure your database is ready:

### 1. Create Database

```bash
# Connect to MySQL
mysql -u root -p

# Create database
CREATE DATABASE partysnap CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# Verify
SHOW DATABASES;

# Exit
exit
```

### 2. Run Schema Script

```bash
# From backend directory
mysql -u root -p partysnap < src/main/resources/sql/schema.sql
```

### 3. (Optional) Load Sample Data

```bash
mysql -u root -p partysnap < src/main/resources/sql/data.sql
```

### 4. Verify Tables Created

```bash
mysql -u root -p partysnap

# Inside MySQL
SHOW TABLES;

# Should show: parties, guests, photos, countdowns, etc.
```

---

## 🔍 Verify Configuration

### Test DataSource Connection

#### If using WildFly CLI:
```bash
jboss-cli.bat --connect
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
```

#### If using application-level DataSource:
Check WildFly logs after deployment:
```bash
# Look for lines like:
# "Bound data source [java:/PartySnapDS]"
# "Successfully validated connection"
```

### Test from Application

Deploy your application and check the logs:
```bash
mvn clean package wildfly:deploy

# Watch the logs
tail -f %WILDFLY_HOME%\standalone\log\server.log
```

Look for:
- ✅ `Bound data source [java:/PartySnapDS]`
- ✅ `HHH000412: Hibernate ORM core version`
- ✅ `HHH000400: Using dialect: org.hibernate.dialect.MySQLDialect`

---

## 🔧 Configuration Files Reference

### Current Configuration

Your `persistence.xml` references the DataSource:
```xml
<!-- File: backend/src/main/resources/META-INF/persistence.xml -->
<jta-data-source>java:/PartySnapDS</jta-data-source>
```

This means your application expects a DataSource named **`PartySnapDS`** to be available.

### Connection Details You Need

| Setting | Value | Where to Change |
|---------|-------|-----------------|
| **Database Type** | MySQL | `partysnap-ds.xml` line 17 |
| **Host** | localhost | `partysnap-ds.xml` line 14 |
| **Port** | 3306 | `partysnap-ds.xml` line 14 |
| **Database Name** | partysnap | `partysnap-ds.xml` line 14 |
| **Username** | root | `partysnap-ds.xml` line 21 |
| **Password** | yourpassword | `partysnap-ds.xml` line 22 |

---

## 🌐 Environment-Specific Configuration

### Development (Local MySQL)
```xml
<connection-url>jdbc:mysql://localhost:3306/partysnap?useSSL=false&amp;serverTimezone=UTC</connection-url>
<user-name>root</user-name>
<password>yourpassword</password>
```

### Production (Azure SQL)
```xml
<connection-url>jdbc:sqlserver://yourserver.database.windows.net:1433;database=partysnap;encrypt=true</connection-url>
<user-name>yourusername@yourserver</user-name>
<password>yourpassword</password>
```

Change the driver to:
```xml
<driver>sqlserver</driver>
```

---

## ⚠️ Common Issues

### Issue: "Data source not found"
**Solution:** Ensure DataSource name matches in both files:
- `persistence.xml`: `<jta-data-source>java:/PartySnapDS</jta-data-source>`
- `partysnap-ds.xml`: `jndi-name="java:/PartySnapDS"`

### Issue: "Access denied for user"
**Solution:** Check username/password in `partysnap-ds.xml`

### Issue: "Unknown database 'partysnap'"
**Solution:** Create the database first:
```sql
CREATE DATABASE partysnap;
```

### Issue: "Communications link failure"
**Solution:** 
1. Verify MySQL is running: `mysql -u root -p`
2. Check host/port in connection URL
3. Check firewall settings

---

## 🎯 Quick Start Checklist

- [ ] Create MySQL database: `CREATE DATABASE partysnap;`
- [ ] Run schema script: `mysql -u root -p partysnap < schema.sql`
- [ ] Update `backend/src/main/webapp/WEB-INF/partysnap-ds.xml`:
  - [ ] Connection URL (line 14)
  - [ ] Username (line 21)
  - [ ] Password (line 22)
- [ ] Build and deploy: `mvn clean package wildfly:deploy`
- [ ] Verify in logs: Look for "Bound data source [java:/PartySnapDS]"

---

## 📞 Need Help?

If you encounter issues:

1. **Check WildFly logs:**
   ```bash
   tail -f %WILDFLY_HOME%\standalone\log\server.log
   ```

2. **Test MySQL connection manually:**
   ```bash
   mysql -h localhost -P 3306 -u root -p partysnap
   ```

3. **Verify DataSource in WildFly CLI:**
   ```bash
   jboss-cli.bat --connect
   /subsystem=datasources/data-source=PartySnapDS:read-resource
   ```

---

**That's it! Your database should now be configured. 🎉**
