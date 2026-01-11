@echo off
echo ================================================
echo   BSIC Bank Data Quality Monitor - Demarrage
echo ================================================
echo.

echo [1/4] Demarrage des services Docker...
docker-compose -f docker-compose.full.yml up -d mysql redis
echo Attente de MySQL (30 secondes)...
timeout /t 30 /nobreak > nul

echo.
echo [2/4] Installation des dependances...
call npm install

echo.
echo [3/4] Build du frontend...
call npm run build

echo.
echo [4/4] Configuration terminee!
echo.
echo ================================================
echo   POUR DEMARRER L'APPLICATION:
echo ================================================
echo.
echo 1. Ouvrez un NOUVEAU terminal et executez:
echo    cd backend-java
echo    mvn spring-boot:run
echo.
echo 2. Ouvrez un AUTRE terminal et executez:
echo    npm run preview
echo.
echo 3. Ouvrez votre navigateur:
echo    http://localhost:4173
echo.
echo Identifiants: admin@bsic.ci / admin123
echo ================================================
pause
