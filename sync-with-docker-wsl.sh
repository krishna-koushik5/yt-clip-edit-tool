#!/bin/bash

# Docker Sync Script for Clip Edit Tool using WSL and rsync
# Run this in WSL after installing Docker Desktop

echo "🐳 Docker Sync Script for Clip Edit Tool (WSL + rsync)"
echo "======================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Check if we're in WSL - improved detection
if [[ -f /proc/version ]] && grep -q Microsoft /proc/version; then
    print_status "Running in WSL environment"
elif [[ -f /proc/version ]] && grep -q microsoft /proc/version; then
    print_status "Running in WSL environment"
elif [[ -f /proc/version ]] && grep -q WSL /proc/version; then
    print_status "Running in WSL environment"
elif [[ "$WSL_DISTRO_NAME" != "" ]]; then
    print_status "Running in WSL environment ($WSL_DISTRO_NAME)"
else
    print_warning "WSL detection unclear, but continuing..."
fi

# Check if Docker is available
echo -e "\n1. ${YELLOW}Checking Docker status...${NC}"
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    print_status "Docker is available: $DOCKER_VERSION"
else
    print_error "Docker is not available. Please install Docker Desktop first."
    exit 1
fi

# Check if Docker daemon is running
echo -e "\n2. ${YELLOW}Checking Docker daemon...${NC}"
if docker info &> /dev/null; then
    print_status "Docker daemon is running"
else
    print_error "Docker daemon is not running. Please start Docker Desktop."
    exit 1
fi

# Check if rsync is available
echo -e "\n3. ${YELLOW}Checking rsync availability...${NC}"
if command -v rsync &> /dev/null; then
    RSYNC_VERSION=$(rsync --version | head -n1)
    print_status "rsync is available: $RSYNC_VERSION"
else
    print_warning "rsync not found, installing..."
    sudo apt update && sudo apt install -y rsync
    if command -v rsync &> /dev/null; then
        print_status "rsync installed successfully"
    else
        print_error "Failed to install rsync"
        exit 1
    fi
fi

# Check WSL2 status
echo -e "\n4. ${YELLOW}Checking WSL2 status...${NC}"
if uname -a | grep -q "Microsoft" || uname -a | grep -q "microsoft" || uname -a | grep -q "WSL"; then
    print_status "WSL2 is running"
else
    print_warning "WSL2 status unclear, but continuing..."
fi

# Clean up any existing containers
echo -e "\n5. ${YELLOW}Cleaning up existing containers...${NC}"
if docker-compose down &> /dev/null; then
    print_status "Existing containers stopped"
else
    print_info "No existing containers to clean"
fi

# Sync project files using rsync (if needed)
echo -e "\n6. ${YELLOW}Syncing project files...${NC}"
PROJECT_DIR="/mnt/c/Users/skill/Desktop/test2 - Copy - Copy (2)/Altrd-youtube-main"
CURRENT_DIR=$(pwd)

if [[ "$PROJECT_DIR" != "$CURRENT_DIR" ]]; then
    print_info "Syncing files from Windows to WSL..."
    rsync -av --exclude='node_modules' --exclude='.next' --exclude='*.exe' --exclude='temp' --exclude='*.mp3' --exclude='*.mp4' "$PROJECT_DIR/" ./
    print_status "File sync completed"
else
    print_info "Already in project directory"
fi

# Verify essential files
echo -e "\n7. ${YELLOW}Verifying essential files...${NC}"
ESSENTIAL_FILES=("docker-compose.yml" "Dockerfile" "package.json" "src" "public")
MISSING_FILES=()

for file in "${ESSENTIAL_FILES[@]}"; do
    if [[ -e "$file" ]]; then
        print_status "Found: $file"
    else
        MISSING_FILES+=("$file")
        print_error "Missing: $file"
    fi
done

if [[ ${#MISSING_FILES[@]} -gt 0 ]]; then
    print_error "Missing essential files. Cannot proceed."
    exit 1
fi

# Build and start the application
echo -e "\n8. ${YELLOW}Building and starting with Docker Compose...${NC}"
print_info "This may take several minutes on first build..."

if docker-compose up --build; then
    echo -e "\n${GREEN}🎉 Docker sync complete!${NC}"
    echo -e "${BLUE}Your application should be available at: http://localhost:8247${NC}"
else
    print_error "Docker Compose failed. Check the error messages above."
    echo -e "\n${YELLOW}Troubleshooting tips:${NC}"
    echo -e "${BLUE}- Ensure Docker Desktop is running${NC}"
    echo -e "${BLUE}- Check that WSL2 integration is enabled${NC}"
    echo -e "${BLUE}- Verify you have enough disk space${NC}"
    echo -e "${BLUE}- Check the Docker logs for specific errors${NC}"
    exit 1
fi
