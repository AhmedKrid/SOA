# Fix WildFly SQL Server Driver Issue

## The Problem

WildFly deployment is failing with:
```
jboss.jdbc-driver.sqlserver is missing
```

This means WildFly doesn't have the SQL Server JDBC driver installed.

## Quick Fix: Add SQL Server Driver to WildFly

### Step 1: Download SQL Server JDBC Driver

The driver is already in your Maven repository! Just copy it to WildFly.

```powershell
# The driver is here:
# C:\Users\ahmed\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar
```

### Step 2: Add Driver Module to WildFly

```powershell
# Create module directory
mkdir C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main

# Copy JDBC driver
copy C:\Users\ahmed\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main\

# Copy auth DLL (for Windows Authentication)
copy C:\Users\ahmed\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\auth\x64\mssql-jdbc_auth-12.4.2.x64.dll C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main\
```

### Step 3: Create module.xml

Create file: `C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main\module.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<module xmlns="urn:jboss:module:1.9" name="com.microsoft.sqlserver">
    <resources>
        <resource-root path="mssql-jdbc-12.4.2.jre11.jar"/>
    </resources>
    <dependencies>
        <module name="javax.api"/>
        <module name="javax.transaction.api"/>
        <module name="javax.xml.bind.api"/>
    </dependencies>
</module>
```

### Step 4: Register Driver in WildFly

Start WildFly CLI:

```powershell
cd C:\wildfly-27.0.1.Final\bin
jboss-cli.bat --connect
```

Run these commands:

```
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)

:reload
```

## Alternative: Simpler Approach - Use Standalone DataSource

Since you're using LocalDB with Windows Authentication, you can simplify by removing the DataSource XML file and configuring directly in WildFly.

### Remove partysnap-ds.xml

```powershell
# Delete or rename the file
mv C:\Users\ahmed\Desktop\SOA\backend\src\main\webapp\WEB-INF\partysnap-ds.xml C:\Users\ahmed\Desktop\SOA\backend\src\main\webapp\WEB-INF\partysnap-ds.xml.bak
```

### Configure in WildFly CLI

```powershell
cd C:\wildfly-27.0.1.Final\bin
jboss-cli.bat --connect
```

```
# Add driver
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)

# Add datasource
data-source add --name=PartySnapDS --jndi-name=java:/PartySnapDS --driver-name=sqlserver --connection-url="jdbc:sqlserver://(localdb)\\mssqllocaldb;databaseName=partysnap;integratedSecurity=true;encrypt=true;trustServerCertificate=true" --enabled=true

# Test connection
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool

:reload
```

## Rebuild and Deploy

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend

# Rebuild
mvn clean package -DskipTests

# Deploy
mvn wildfly:deploy
```

## Quick Commands Summary

```powershell
# 1. Setup driver module
mkdir C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main
copy C:\Users\ahmed\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main\

# 2. Create module.xml (see above)

# 3. Register in WildFly
cd C:\wildfly-27.0.1.Final\bin
jboss-cli.bat --connect
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)
:reload
exit

# 4. Rebuild and deploy
cd C:\Users\ahmed\Desktop\SOA\backend
mvn clean package -DskipTests
mvn wildfly:deploy
```

That's it! The SQL Server driver will be available and your app should deploy successfully.
