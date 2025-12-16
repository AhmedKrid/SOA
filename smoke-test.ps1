
$baseUrl = "http://localhost:8080/partysnap/api"

# Functions for colorful output
function Print-Info { param($msg) Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Print-Success { param($msg) Write-Host "[SUCCESS] $msg" -ForegroundColor Green }
function Print-Error { param($msg) Write-Host "[ERROR] $msg" -ForegroundColor Red }

Print-Info "Starting Smoke Test for PartySnap Backend..."

# 1. Create Party
Print-Info "Creating a new party..."
$partyBody = @{
    name      = "Smoke Test Party"
    hostName  = "Tester"
    eventDate = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
} | ConvertTo-Json

try {
    $partyResponse = Invoke-RestMethod -Uri "$baseUrl/parties" -Method Post -Body $partyBody -ContentType "application/json"
    $partyId = $partyResponse.id
    Print-Success "Party created with ID: $partyId"
}
catch {
    Print-Error "Failed to create party. Error: $_"
    exit 1
}

# 2. Create Guest
Print-Info "Creating a guest for Party ID: $partyId..."
$guestBody = @{
    name    = "John Doe"
    partyId = $partyId
} | ConvertTo-Json

try {
    $guestResponse = Invoke-RestMethod -Uri "$baseUrl/guests/party/$partyId" -Method Post -Body $guestBody -ContentType "application/json"
    $guestId = $guestResponse.id
    Print-Success "Guest created with ID: $guestId"
}
catch {
    Print-Error "Failed to create guest. Error: $_"
    exit 1
}

# 3. Upload Photo
Print-Info "Uploading a photo for Guest ID: $guestId..."
# Small white pixel base64
$base64Image = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
$photoBody = @{
    partyId       = $partyId
    guestId       = $guestId
    imageUrl      = "smoke_test.png"
    base64Content = $base64Image
} | ConvertTo-Json

try {
    $photoResponse = Invoke-RestMethod -Uri "$baseUrl/photos" -Method Post -Body $photoBody -ContentType "application/json"
    $photoId = $photoResponse.id
    Print-Success "Photo uploaded with ID: $photoId"
}
catch {
    Print-Error "Failed to upload photo. Error: $_"
    exit 1
}

# 4. Verify Photo
Print-Info "Verifying photos for Party ID: $partyId..."
try {
    $photosResponse = Invoke-RestMethod -Uri "$baseUrl/photos/party/$partyId" -Method Get
    if ($photosResponse.Count -gt 0) {
        Print-Success "Verification Successful! Found $($photosResponse.Count) photos."
        $photosResponse | Format-Table id, imageUrl, guestId
    }
    else {
        Print-Error "Verification Failed! No photos found."
        exit 1
    }
}
catch {
    Print-Error "Failed to retrieve photos. Error: $_"
    exit 1
}

Print-Success "Smoke Test Complete! All functionalities verified."
