# Docker Sync Script for Clip Edit Tool
# Run this after installing Docker Desktop

Write-Host "🐳 Docker Sync Script for Clip Edit Tool" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# Check if Docker is running
Write-Host "`n1. Checking Docker status..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($dockerVersion) {
        Write-Host "✅ Docker is available: $dockerVersion" -ForegroundColor Green
    } else {
        Write-Host "❌ Docker is not available. Please install Docker Desktop first." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Docker is not available. Please install Docker Desktop first." -ForegroundColor Red
    exit 1
}

# Check if Docker daemon is running
Write-Host "`n2. Checking Docker daemon..." -ForegroundColor Yellow
try {
    $dockerInfo = docker info 2>$null
    if ($dockerInfo) {
        Write-Host "✅ Docker daemon is running" -ForegroundColor Green
    } else {
        Write-Host "❌ Docker daemon is not running. Please start Docker Desktop." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Docker daemon is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

# Check WSL2 integration
Write-Host "`n3. Checking WSL2 integration..." -ForegroundColor Yellow
try {
    $wslStatus = wsl --list --verbose 2>$null
    if ($wslStatus -like "*Debian*") {
        Write-Host "✅ WSL2 Debian is available" -ForegroundColor Green
    } else {
        Write-Host "❌ WSL2 Debian not found. Please check WSL2 setup." -ForegroundColor Red
    }
} catch {
    Write-Host "❌ WSL2 check failed" -ForegroundColor Red
}

# Clean up any existing containers
Write-Host "`n4. Cleaning up existing containers..." -ForegroundColor Yellow
try {
    docker-compose down 2>$null
    Write-Host "✅ Existing containers stopped" -ForegroundColor Green
} catch {
    Write-Host "ℹ️  No existing containers to clean" -ForegroundColor Blue
}

# Build and start the application
Write-Host "`n5. Building and starting with Docker Compose..." -ForegroundColor Yellow
Write-Host "   This may take several minutes on first build..." -ForegroundColor Blue

try {
    docker-compose up --build
} catch {
    Write-Host "❌ Docker Compose failed. Check the error messages above." -ForegroundColor Red
    Write-Host "`nTroubleshooting tips:" -ForegroundColor Yellow
    Write-Host "- Ensure Docker Desktop is running" -ForegroundColor White
    Write-Host "- Check that WSL2 integration is enabled" -ForegroundColor White
    Write-Host "- Verify you have enough disk space" -ForegroundColor White
    Write-Host "- Check the Docker logs for specific errors" -ForegroundColor White
}

Write-Host "`n🎉 Docker sync complete!" -ForegroundColor Green
Write-Host "Your application should be available at: http://localhost:8247" -ForegroundColor Cyan
