$baseUrl = "http://localhost:8080/partysnap/api"

try {
    $party = Invoke-RestMethod -Uri "$baseUrl/parties/1" -Method Get -ErrorAction Stop
    Write-Host "[SUCCESS] Found Party ID: $($party.id)" -ForegroundColor Green
    Write-Host "Name: $($party.name)"
}
catch {
    Write-Host "[ERROR] Could not find Party ID 1. Data might have been lost." -ForegroundColor Red
    Write-Host $_
}
