@echo off
title Stack IA Local
color 0A

echo =======================================
echo    ARRANCANDO STACK IA LOCAL
echo =======================================
echo.

:: 1. Verificar que Ollama esta corriendo
echo [1/3] Iniciando Ollama...
tasklist /FI "IMAGENAME eq ollama.exe" 2>NUL | find /I /N "ollama.exe">NUL
if "%ERRORLEVEL%"=="1" (
    start "" "ollama" serve
    timeout /t 3 /nobreak >nul
    echo     Ollama iniciado.
) else (
    echo     Ollama ya estaba corriendo.
)

:: 2. Iniciar ttyd (terminal web)
echo [2/3] Iniciando terminal web (ttyd)...
start "ttyd" cmd /c "ttyd powershell"
timeout /t 2 /nobreak >nul
echo     Terminal disponible en http://localhost:7681

:: 3. Abrir navegador
echo [3/3] Abriendo Open WebUI...
timeout /t 3 /nobreak >nul
start "" "http://localhost:3000"

echo.
echo =======================================
echo  Todo listo!
echo.
echo  Chat web:      http://localhost:3000
echo  Terminal web:  http://localhost:7681
echo.
echo  Docker corre Open WebUI automaticamente.
echo  No es necesario iniciarlo manualmente.
echo =======================================
echo.
pause
