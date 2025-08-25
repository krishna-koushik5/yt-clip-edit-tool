@echo off
echo Starting WSL Docker Sync with rsync...
echo.
echo This will:
echo 1. Open WSL Debian
echo 2. Navigate to your project
echo 3. Sync files using rsync
echo 4. Build and run with Docker
echo.
pause

wsl bash -c "cd /mnt/c/Users/skill/Desktop/test2\ -\ Copy\ -\ Copy\ \(2\)/Altrd-youtube-main && chmod +x sync-with-docker-wsl.sh && ./sync-with-docker-wsl.sh"
pause
