# PowerShell script to copy mindcare1.jpg to assets/picture folder
# Run this script from the flutter_app directory

$sourceFile = "mindcare1.jpg"
$targetDir = "assets\picture"
$targetFile = "$targetDir\mindcare1.jpg"

# Check if source file exists in current directory
if (Test-Path $sourceFile) {
    Write-Host "Found $sourceFile in current directory" -ForegroundColor Green
    
    # Ensure target directory exists
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        Write-Host "Created directory: $targetDir" -ForegroundColor Yellow
    }
    
    # Copy the file
    Copy-Item -Path $sourceFile -Destination $targetFile -Force
    Write-Host "Successfully copied $sourceFile to $targetFile" -ForegroundColor Green
} else {
    Write-Host "Error: $sourceFile not found in current directory" -ForegroundColor Red
    Write-Host "Please make sure mindcare1.jpg is in the flutter_app folder" -ForegroundColor Yellow
    Write-Host "Current directory: $(Get-Location)" -ForegroundColor Yellow
}

