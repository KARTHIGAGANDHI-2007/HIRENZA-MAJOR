@echo off
setlocal
cd /d "%~dp0"
title CuriousFreaks Launcher
echo ==============================================
echo   CuriousFreaks - starting the project
echo ==============================================
echo.

where java >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Java was not found. Install JDK 21 first - see README.md section 2.
  pause
  exit /b 1
)
where javac >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Java was found but not the JDK compiler ^(javac^). Install a full JDK 21, not just a JRE.
  pause
  exit /b 1
)
java -version

if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo.
  echo [INFO] Created .env from .env.example.
  echo        Open .env now, set DB_PASSWORD to your MySQL password, save it, then run this file again.
  start notepad ".env"
  pause
  exit /b 0
)

set "MVN=mvn"
where mvn >nul 2>nul
if errorlevel 1 (
  set "MVN=%~dp0tools\apache-maven-3.9.9\bin\mvn.cmd"
  if not exist "%~dp0tools\apache-maven-3.9.9\bin\mvn.cmd" (
    echo.
    echo [INFO] Maven not found. Downloading Maven 3.9.9 into the tools folder ^(one time, needs internet^)...
    if not exist "tools" mkdir tools
    powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip' -OutFile 'tools\maven.zip'"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Force 'tools\maven.zip' 'tools'"
    del "tools\maven.zip" >nul 2>nul
  )
)
if not exist "%MVN%" if /i not "%MVN%"=="mvn" (
  echo [ERROR] Could not set up Maven automatically. Install Maven manually - see README.md section 2.
  pause
  exit /b 1
)

echo.
echo [INFO] Starting the backend in a new window. The first start downloads dependencies and can take a few minutes.
start "CuriousFreaks Backend" /D "%~dp0backend" cmd /k ""%MVN%" spring-boot:run"

echo [INFO] Waiting for the server ^(up to about 4 minutes^)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "for($i=0;$i -lt 120;$i++){ try{ Invoke-WebRequest -UseBasicParsing 'http://localhost:8080/api/subjects' -TimeoutSec 2 | Out-Null; exit 0 }catch{ Start-Sleep -Seconds 2 } }; exit 1"
if errorlevel 1 (
  echo.
  echo [WARNING] The server did not answer in time. Look at the "CuriousFreaks Backend" window for the error message,
  echo           then see README.md section 9 Troubleshooting.
  pause
  exit /b 1
)
echo [OK] Server is running. Opening http://localhost:8080
start "" "http://localhost:8080"
echo.
echo Keep the "CuriousFreaks Backend" window open while you use the site. Close it to stop the server.
pause
