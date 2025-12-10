# Simple Test Server - Run Backend Locally
# No deployment needed, just for testing APIs

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PartySnap Test Server" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Starting Jetty server on port 9090..." -ForegroundColor Yellow
Write-Host "Server will be at: http://localhost:9090/partysnap" -ForegroundColor Green
Write-Host ""
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
Write-Host ""

cd backend
mvn jetty:run -Djetty.http.port=9090

