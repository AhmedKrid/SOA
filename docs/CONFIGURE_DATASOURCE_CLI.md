# Configure DataSource in WildFly CLI

## Step-by-Step Commands

### 1. Start WildFly CLI

```powershell
cd C:\wildfly-27.0.1.Final\bin
.\jboss-cli.bat --connect
```

### 2. Add DataSource

Run these commands one by one:

```
# Add DataSource
data-source add --name=PartySnapDS --jndi-name=java:/PartySnapDS --driver-name=sqlserver --connection-url="jdbc:sqlserver://localhost;instanceName=MSSQLLOCALDB;databaseName=partysnap;integratedSecurity=true;encrypt=true;trustServerCertificate=true" --enabled=true

# Test connection
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool

# If test succeeds, reload
:reload

# Exit
exit
```

### 3. Deploy Application

```powershell
cd C:\Users\ahmed\Desktop\SOA\backend
mvn clean package -DskipTests
mvn wildfly:deploy
```

## Full Script

```powershell
# Terminal 1: WildFly should already be running
# If not, start it:
# cd C:\wildfly-27.0.1.Final\bin
# .\standalone.bat

# Terminal 2: Configure DataSource
cd C:\wildfly-27.0.1.Final\bin
.\jboss-cli.bat --connect

# In CLI, run:
data-source add --name=PartySnapDS --jndi-name=java:/PartySnapDS --driver-name=sqlserver --connection-url="jdbc:sqlserver://localhost;instanceName=MSSQLLOCALDB;databaseName=partysnap;integratedSecurity=true;encrypt=true;trustServerCertificate=true" --enabled=true

/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool

:reload

exit

# Deploy
cd C:\Users\ahmed\Desktop\SOA\backend
mvn wildfly:deploy
```

That's it!
