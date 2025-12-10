# Complete WildFly Setup Script
# Run this step by step

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  WildFly SQL Server Driver Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Create module directory
Write-Host "[Step 1/5] Creating module directory..." -ForegroundColor Yellow
$modulePath = "C:\wildfly-27.0.1.Final\modules\system\layers\base\com\microsoft\sqlserver\main"
if (-not (Test-Path $modulePath)) {
    New-Item -ItemType Directory -Path $modulePath -Force | Out-Null
    Write-Host "[OK] Directory created: $modulePath" -ForegroundColor Green
}
else {
    Write-Host "[OK] Directory already exists" -ForegroundColor Green
}

# Step 2: Copy JDBC driver
Write-Host ""
Write-Host "[Step 2/5] Copying SQL Server JDBC driver..." -ForegroundColor Yellow
$jdbcSource = "C:\Users\ahmed\.m2\repository\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar"
$jdbcDest = "$modulePath\mssql-jdbc-12.4.2.jre11.jar"

if (Test-Path $jdbcSource) {
    Copy-Item $jdbcSource -Destination $jdbcDest -Force
    Write-Host "[OK] JDBC driver copied" -ForegroundColor Green
}
else {
    Write-Host "[ERROR] JDBC driver not found at: $jdbcSource" -ForegroundColor Red
    Write-Host "Run: mvn dependency:copy-dependencies" -ForegroundColor Yellow
    exit 1
}

# Step 3: Copy module.xml
Write-Host ""
Write-Host "[Step 3/5] Copying module.xml..." -ForegroundColor Yellow
$moduleXmlSource = "C:\Users\ahmed\Desktop\SOA\module.xml"
$moduleXmlDest = "$modulePath\module.xml"

if (Test-Path $moduleXmlSource) {
    Copy-Item $moduleXmlSource -Destination $moduleXmlDest -Force
    Write-Host "[OK] module.xml copied" -ForegroundColor Green
}
else {
    Write-Host "[ERROR] module.xml not found" -ForegroundColor Red
    exit 1
}

# Step 4: Check if WildFly is running
Write-Host ""
Write-Host "[Step 4/5] Checking WildFly status..." -ForegroundColor Yellow
$wildflyRunning = Get-Process -Name "java" -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "*wildfly*" }

if ($wildflyRunning) {
    Write-Host "[WARNING] WildFly is running. You need to restart it after this setup." -ForegroundColor Yellow
}
else {
    Write-Host "[OK] WildFly is not running" -ForegroundColor Green
}

# Step 5: Show next steps
Write-Host ""
Write-Host "[Step 5/5] Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Next Steps" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Start WildFly:" -ForegroundColor Yellow
Write-Host "   cd C:\wildfly-27.0.1.Final\bin" -ForegroundColor White
Write-Host "   .\standalone.bat" -ForegroundColor White
Write-Host ""
Write-Host "2. In a NEW terminal, register the driver:" -ForegroundColor Yellow
Write-Host "   cd C:\wildfly-27.0.1.Final\bin" -ForegroundColor White
Write-Host "   .\jboss-cli.bat --connect" -ForegroundColor White
Write-Host ""
Write-Host "3. Run this command in CLI:" -ForegroundColor Yellow
Write-Host '   /subsystem=datasources/jdbc-driver=sqlserver:add(driver-name=sqlserver,driver-module-name=com.microsoft.sqlserver,driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver)' -ForegroundColor White
Write-Host ""
Write-Host "4. Reload WildFly:" -ForegroundColor Yellow
Write-Host "   :reload" -ForegroundColor White
Write-Host "   exit" -ForegroundColor White
Write-Host ""
Write-Host "5. Deploy your app:" -ForegroundColor Yellow
Write-Host "   cd C:\Users\ahmed\Desktop\SOA\backend" -ForegroundColor White
Write-Host "   mvn wildfly:deploy" -ForegroundColor White
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Ready to go!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
