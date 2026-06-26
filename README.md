# 🤖 Guía de Instalación — IA Local con Ollama + Open WebUI

Stack completo para correr modelos de lenguaje localmente en Windows, sin nube, sin suscripciones.

**Hardware de referencia:** i5-8400 · 24 GB RAM · RTX 3060 Ti 8 GB VRAM

---

## Requisitos previos — Instaladores manuales

Estos se descargan e instalan manualmente antes de todo lo demás.

### 1. Python 3.11
- Descargar desde: https://www.python.org/downloads/release/python-3119/
- Bajar **Windows installer (64-bit)**
- Durante la instalación marcar obligatoriamente:
  - ✅ **Add python.exe to PATH**
  - ✅ **Install for all users**

> ⚠️ No usar el Python que viene con Visual Studio — es una versión recortada que no sirve.

### 2. Ollama
- Descargar desde: https://ollama.com/download
- Instalar el `.exe` con opciones por defecto
- Ollama corre automáticamente en segundo plano tras la instalación

### 3. Docker Desktop
- Descargar desde: https://www.docker.com/products/docker-desktop/
- Instalar con opciones por defecto
- **Reiniciar el PC** cuando lo pida

---

## Parte 1 — Configurar la RAM para Docker

Por defecto Docker solo usa la mitad de la RAM del sistema. Con modelos grandes esto causa que el PC se congele. Hay que aumentarlo antes de continuar.

Abrir PowerShell y ejecutar:

```powershell
@"
[wsl2]
memory=20GB
processors=6
swap=4GB
"@ | Out-File -FilePath "$env:USERPROFILE\.wslconfig" -Encoding utf8
```

Luego reiniciar WSL:

```powershell
wsl --shutdown
```

Cerrar y volver a abrir Docker Desktop.

---

## Parte 2 — Descargar modelos en Ollama

Abrir PowerShell y descargar los modelos recomendados para 8 GB de VRAM:

```powershell
# Mejor modelo para código (autocompletado, scripts, organización de archivos)
ollama pull qwen2.5-coder:7b

# Mejor modelo para chat y razonamiento general
ollama pull qwen3.5:9b
```

Para ver todos los modelos instalados:

```powershell
ollama list
```

### Modelos opcionales (requieren más VRAM o RAM)

```powershell
# Devstral Small 2 — especializado en agentes de código (15 GB, usa RAM del sistema)
ollama pull devstral-small-2
```

> ⚠️ Devstral con 8 GB de VRAM usa la RAM del sistema como desbordamiento. Funciona pero es lento. Recomendado solo para pruebas.

---

## Parte 3 — Levantar Open WebUI con Docker

Ejecutar en PowerShell:

```powershell
docker run -d -p 3000:8080 --add-host=host.docker.internal:host-gateway -v open-webui:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main
```

Abrir en el navegador:

```
http://localhost:3000
```

La primera vez pide crear una cuenta local — usar cualquier email y contraseña. Esta cuenta es solo para la interfaz, no sale a internet.

> ✅ La primera cuenta creada queda automáticamente como administrador.

### Seleccionar modelo en el chat

Una vez dentro, en la parte superior del chat hay un dropdown con todos los modelos descargados en Ollama. Seleccionar el que se quiera usar.

---

## Parte 4 — Activar búsqueda web

Dentro de Open WebUI ir a **Ajustes → Admin Panel → Web Search** y activar la opción. Usar **SearXNG** como motor — es gratuito y no requiere API key.

Una vez activado, en el chat aparece un ícono de globo 🌐 en la barra inferior para activar búsqueda web por conversación.

---

## Parte 5 — Conectar terminal (acceso a archivos)

Open WebUI incluye **Open Terminal** (experimental) que permite conectar una terminal al chat para que el modelo pueda ejecutar comandos y tocar archivos.

### Opción A — Manual

**Paso 1** — Instalar ttyd:

```powershell
winget install tsl0922.ttyd
```

**Paso 2** — Levantarlo:

```powershell
ttyd powershell
```

**Paso 3** — En Open WebUI ir a **Ajustes → Integraciones → Open Terminal → +** y agregar:

| Campo | Valor |
|---|---|
| Nombre | El que quieras (ej: `MiPC`) |
| URL | `http://localhost:7681` |

Guardar. Desde el chat ya se puede acceder a la terminal integrada.

---

### Opción B — Con .bat automático ⭐

Guardar el siguiente archivo como `arrancar_ia.bat` en el Escritorio y ejecutarlo con doble click:

```bat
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
```

> ✅ Docker arranca Open WebUI automáticamente al iniciar Windows gracias al flag `--restart always` del comando de instalación. El .bat solo necesita iniciar Ollama y ttyd.

---

## Referencia rápida — Modelos por hardware

| GPU | VRAM | Modelo recomendado |
|---|---|---|
| RTX 3060 Ti (referencia) | 8 GB | `qwen2.5-coder:7b` |
| RTX 3080 / 4070 | 12–16 GB | `qwen3:14b` |
| RTX 3090 / 4090 | 24 GB | `qwen3:30b` |
| Dos RTX 4090 | 48 GB | `llama3.3:70b` |

---

## Referencia rápida — Comandos útiles

```powershell
# Ver modelos instalados
ollama list

# Chatear con un modelo directo en terminal
ollama run qwen2.5-coder:7b

# Ver estado de Docker
docker ps

# Reiniciar Open WebUI
docker restart open-webui

# Ver logs de Open WebUI si algo falla
docker logs open-webui

# Actualizar Open WebUI a la versión más reciente
docker stop open-webui
docker rm open-webui
docker pull ghcr.io/open-webui/open-webui:main
docker run -d -p 3000:8080 --add-host=host.docker.internal:host-gateway -v open-webui:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main
```
