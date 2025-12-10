# Complete WildFly Setup and Deployment
# This script will start WildFly, configure database, and deploy your app

param(
    [switch]$StartOnly,
    [switch]$ConfigureOnly,
    [switch]$DeployOnly
)

$WILDFLY_HOME = "C:\wildfly-27.0.1.Final"
$PROJECT_DIR = "C:\Users\ahmed\Desktop\SOA\backend"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PartySnap Backend Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if WildFly exists
if (-not (Test-Path "$WILDFLY_HOME\bin\standalone.bat")) {
    Write-Host "[ERROR] WildFly not found at: $WILDFLY_HOME" -ForegroundColor Red
    Write-Host "Please download WildFly from:" -ForegroundColor Yellow
    Write-Host "https://github.com/wildfly/wildfly/releases/download/27.0.1.Final/wildfly-27.0.1.Final.zip" -ForegroundColor Yellow
    exit 1
}

# Function to check if WildFly is running
function Test-WildFlyRunning {
    $wildflyProcess = Get-Process -Name "java" -ErrorAction SilentlyContinue | Where-Object {
        $_.MainWindowTitle -like "*WildFly*" -or $_.Path -like "*wildfly*"
    }
    return $null -ne $wildflyProcess
}

# Step 1: Start WildFly
if (-not $ConfigureOnly -and -not $DeployOnly) {
    Write-Host "[Step 1/3] Starting WildFly..." -ForegroundColor Yellow
    
    if (Test-WildFlyRunning) {
        Write-Host "[OK] WildFly is already running" -ForegroundColor Green
    } else {
        Write-Host "Starting WildFly in a new window..." -ForegroundColor White
        Write-Host "Please wait for WildFly to start (look for 'started in XXXXms')" -ForegroundColor White
        Write-Host ""
        
        Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$WILDFLY_HOME\bin'; .\standalone.bat"
        
        Write-Host "Waiting for WildFly to start..." -ForegroundColor Yellow
        Start-Sleep -Seconds 15
        
        # Check if started
        $maxAttempts = 12
        $attempt = 0
        while ($attempt -lt $maxAttempts) {
            try {
                $response = Invoke-WebRequest -Uri "http://localhost:8080" -TimeoutSec 2 -ErrorAction Stop
                Write-Host "[OK] WildFly started successfully!" -ForegroundColor Green
                break
            } catch {
                $attempt++
                Write-Host "Waiting... ($attempt/$maxAttempts)" -ForegroundColor Gray
                Start-Sleep -Seconds 5
            }
        }
        
        if ($attempt -eq $maxAttempts) {
            Write-Host "[WARNING] Could not verify WildFly started. Please check the WildFly window." -ForegroundColor Yellow
            Write-Host "Press Enter when you see 'WildFly Full started in XXXXms'" -ForegroundColor Yellow
            Read-Host
        }
    }
    
    if ($StartOnly) {
        Write-Host ""
        Write-Host "WildFly started. Exiting..." -ForegroundColor Green
        exit 0
    }
}

# Step 2: Configure Database
if (-not $StartOnly -and -not $DeployOnly) {
    Write-Host ""
    Write-Host "[Step 2/3] Configuring Database..." -ForegroundColor Yellow
    
    # Create CLI commands file
    $cliCommands = @"
/subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)
data-source add --name=PartySnapDS --jndi-name=java:/PartySnapDS --driver-name=sqlserver --connection-url="jdbc:sqlserver://localhost;instanceName=MSSQLLOCALDB;databaseName=partysnap;integratedSecurity=true;encrypt=true;trustServerCertificate=true" --enabled=true
/subsystem=datasources/data-source=PartySnapDS:test-connection-in-pool
:reload
"@
    
    $cliFile = "$env:TEMP\wildfly-setup.cli"
    $cliCommands | Out-File -FilePath $cliFile -Encoding ASCII
    
    Write-Host "Running CLI commands..." -ForegroundColor White
    & "$WILDFLY_HOME\bin\jboss-cli.bat" --connect --file="$cliFile" 2>&1 | Out-String | Write-Host
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Database configured successfully!" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] Database configuration may have failed. Check output above." -ForegroundColor Yellow
    }
    
    Remove-Item $cliFile -ErrorAction SilentlyContinue
    
    if ($ConfigureOnly) {
        Write-Host ""
        Write-Host "Database configured. Exiting..." -ForegroundColor Green
        exit 0
    }
    
    Write-Host "Waiting for WildFly to reload..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
}

# Step 3: Deploy Application
if (-not $StartOnly -and -not $ConfigureOnly) {
    Write-Host ""
    Write-Host "[Step 3/3] Deploying Application..." -ForegroundColor Yellow
    
    cd $PROJECT_DIR
    
    Write-Host "Building application..." -ForegroundColor White
    mvn clean package -DskipTests 2>&1 | Out-String | Write-Host
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Build successful!" -ForegroundColor Green
        
        Write-Host "Deploying to WildFly..." -ForegroundColor White
        mvn wildfly:deploy 2>&1 | Out-String | Write-Host
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] Deployment successful!" -ForegroundColor Green
        } else {
            Write-Host "[ERROR] Deployment failed!" -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "[ERROR] Build failed!" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your backend is running at:" -ForegroundColor Yellow
Write-Host "  http://localhost:8080/partysnap" -ForegroundColor White
Write-Host ""
Write-Host "Test it:" -ForegroundColor Yellow
Write-Host "  curl http://localhost:8080/partysnap/api/parties" -ForegroundColor White
Write-Host ""
Write-Host "Import Postman collection:" -ForegroundColor Yellow
Write-Host "  C:\Users\ahmed\Desktop\SOA\PartySnap_API_Collection.json" -ForegroundColor White
Write-Host ""
