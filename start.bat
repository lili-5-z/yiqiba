@echo off
setlocal enabledelayedexpansion
title Yiqiba - One-click Start

rem ============================================================
rem  Yiqiba one-click start (frontend + backend)
rem  1. Maven build: frontend assets + backend code -> target\yiqiba.war
rem  2. Stop the old process listening on port 18080
rem  3. Clean old deployment and copy the new WAR
rem  4. Start Tomcat, wait until the port is ready, show and open URL
rem ============================================================

set "APP_NAME=yiqiba"
set "HTTP_PORT=18080"

rem Tomcat used by this project (forced, ignore the system CATALINA_HOME)
set "TOMCAT_DIR=C:\Users\chash\.local\share\tomcat9"
set "CATALINA_HOME=%TOMCAT_DIR%"
if "%JAVA_HOME%"=="" set "JAVA_HOME=D:\JDK"

set "WEBAPPS=%CATALINA_HOME%\webapps"
set "WORK_DIR=%CATALINA_HOME%\work\Catalina\localhost\%APP_NAME%"
set "WAR_SRC=%~dp0target\%APP_NAME%.war"
set "APP_URL=http://localhost:%HTTP_PORT%/%APP_NAME%/"

rem Must resolve the full mvn.cmd path; call "mvn" would hit the Unix script without extension
set "MVN="
for /f "delims=" %%M in ('where mvn.cmd 2^>nul') do if not defined MVN set "MVN=%%M"
if not defined MVN set "MVN=D:\apache-maven-3.9.16\bin\mvn.cmd"

echo ==========================================
echo  Yiqiba one-click start (frontend + backend)
echo  Port   : %HTTP_PORT%
echo  Tomcat : %CATALINA_HOME%
echo  Maven  : %MVN%
echo ==========================================

if not exist "%CATALINA_HOME%\bin\catalina.bat" (
    echo [ERROR] Tomcat not found. Check TOMCAT_DIR: %CATALINA_HOME%
    pause
    exit /b 1
)
if not exist "%MVN%" (
    echo [ERROR] Maven not found. Check MVN path: %MVN%
    pause
    exit /b 1
)

echo.
echo [1/4] Building frontend + backend, please wait...
pushd "%~dp0"
call "%MVN%" -q clean package -DskipTests
if errorlevel 1 (
    popd
    echo.
    echo [ERROR] Build failed. Startup stopped, see Maven logs above.
    pause
    exit /b 1
)
popd
if not exist "%WAR_SRC%" (
    echo [ERROR] WAR not generated: %WAR_SRC%
    pause
    exit /b 1
)
echo       Build OK

echo.
echo [2/4] Stopping old process on port %HTTP_PORT%...
set "FOUND="
set "LAST_PID="
for /f "tokens=5" %%P in ('netstat -ano ^| findstr /r /c:":%HTTP_PORT% .*LISTENING"') do (
    if not "%%P"=="0" if not "%%P"=="!LAST_PID!" (
        echo       Kill PID=%%P
        taskkill /F /PID %%P >nul 2>&1
        set "LAST_PID=%%P"
        set "FOUND=1"
    )
)
if not defined FOUND echo       No old process running
ping -n 3 127.0.0.1 >nul

echo.
echo [3/4] Cleaning old deployment and copying WAR...
if exist "%WEBAPPS%\%APP_NAME%" rmdir /s /q "%WEBAPPS%\%APP_NAME%"
if exist "%WEBAPPS%\%APP_NAME%.war" del /f /q "%WEBAPPS%\%APP_NAME%.war"
if exist "%WORK_DIR%" rmdir /s /q "%WORK_DIR%"
copy /y "%WAR_SRC%" "%WEBAPPS%\%APP_NAME%.war" >nul
echo       Copied to %WEBAPPS%\%APP_NAME%.war

echo.
echo [4/4] Starting Tomcat, waiting for service...
start "Yiqiba Tomcat" /min "%CATALINA_HOME%\bin\catalina.bat" run

set "READY="
for /l %%I in (1,1,45) do (
    netstat -ano | findstr /r /c:":%HTTP_PORT% .*LISTENING" >nul 2>&1
    if not errorlevel 1 (
        set "READY=1"
        goto :STARTED
    )
    ping -n 3 127.0.0.1 >nul
)

:STARTED
echo.
if defined READY (
    echo ==========================================
    echo   STARTED SUCCESSFULLY
    echo.
    echo   URL: %APP_URL%
    echo ==========================================
    start "" "%APP_URL%"
) else (
    echo [ERROR] Timeout waiting for port %HTTP_PORT%.
    echo Check the log in the minimized window titled "Yiqiba Tomcat".
)
echo.
pause
