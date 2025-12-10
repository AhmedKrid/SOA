# PartySnap Server - Quick Start Script
# This script starts WildFly and deploys your application

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PartySnap Server - Quick Start" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if WildFly is installed
if (-not $env:WILDFLY_HOME) {
    Write-Host "WARNING: WILDFLY_HOME environment variable not set!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please set WILDFLY_HOME to your WildFly installation directory." -ForegroundColor Yellow
    Write-Host "Example:" -ForegroundColor Yellow
    Write-Host '  $env:WILDFLY_HOME = "C:\wildfly-27.0.0.Final"' -ForegroundColor Gray
    Write-Host ""
    Write-Host "Or enter the path now:" -ForegroundColor Yellow
    $wildflyPath = Read-Host "WildFly installation path"
    
    if ($wildflyPath -and (Test-Path "$wildflyPath\bin\standalone.bat")) {
        $env:WILDFLY_HOME = $wildflyPath
        Write-Host "[OK] WILDFLY_HOME set to: $wildflyPath" -ForegroundColor Green
    }
    else {
        Write-Host "[ERROR] Invalid WildFly path!" -ForegroundColor Red
        Write-Host ""
        Write-Host "Download WildFly from: https://www.wildfly.org/downloads/" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host "WildFly Home: $env:WILDFLY_HOME" -ForegroundColor Green
Write-Host ""

# Ask user what to do
Write-Host "What would you like to do?" -ForegroundColor Cyan
Write-Host "1. Start WildFly (normal mode)" -ForegroundColor White
Write-Host "2. Start WildFly (debug mode - port 8787)" -ForegroundColor White
Write-Host "3. Deploy application only" -ForegroundColor White
Write-Host "4. Build and deploy" -ForegroundColor White
Write-Host "5. Stop WildFly" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Enter choice (1-5)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Starting WildFly in normal mode..." -ForegroundColor Green
        Write-Host "Server will be available at: http://localhost:8080" -ForegroundColor Yellow
        Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
        Write-Host ""
        & "$env:WILDFLY_HOME\bin\standalone.bat"
    }
    
    "2" {
        Write-Host ""
        Write-Host "Starting WildFly in DEBUG mode..." -ForegroundColor Green
        Write-Host "Server: http://localhost:8080" -ForegroundColor Yellow
        Write-Host "Debug port: 8787" -ForegroundColor Yellow
        Write-Host "Attach your IDE debugger to port 8787" -ForegroundColor Yellow
        Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
        Write-Host ""
        & "$env:WILDFLY_HOME\bin\standalone.bat" --debug
    }
    
    "3" {
        Write-Host ""
        Write-Host "Deploying application..." -ForegroundColor Green
        cd "$PSScriptRoot\backend"
        mvn wildfly:deploy
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "[OK] Deployment successful!" -ForegroundColor Green
            Write-Host "API available at: http://localhost:8080/partysnap/api" -ForegroundColor Yellow
        }
        else {
            Write-Host ""
            Write-Host "[ERROR] Deployment failed!" -ForegroundColor Red
        }
    }
    
    "4" {
        Write-Host ""
        Write-Host "Building application..." -ForegroundColor Green
        cd "$PSScriptRoot\backend"
        mvn clean package -DskipTests
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "[OK] Build successful!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Deploying application..." -ForegroundColor Green
            mvn wildfly:deploy
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host ""
                Write-Host "[OK] Deployment successful!" -ForegroundColor Green
                Write-Host "API available at: http://localhost:8080/partysnap/api" -ForegroundColor Yellow
            }
            else {
                Write-Host ""
                Write-Host "[ERROR] Deployment failed!" -ForegroundColor Red
            }
        }
        else {
            Write-Host ""
            Write-Host "[ERROR] Build failed!" -ForegroundColor Red
        }
    }
    
    "5" {
        Write-Host ""
        Write-Host "Stopping WildFly..." -ForegroundColor Yellow
        & "$env:WILDFLY_HOME\bin\jboss-cli.bat" --connect command=:shutdown
        Write-Host "[OK] WildFly stopped" -ForegroundColor Green
    }
    
    default {
        Write-Host "Invalid choice!" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Done!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
