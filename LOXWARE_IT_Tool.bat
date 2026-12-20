@echo off
title LOXWARE - Consola de Soporte Tecnico e Infraestructura TI v2.3
color 0B
mode con: cols=92 lines=38

:: Verificar permisos de Administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo ========================================================================================
    echo   [LOXWARE TI - ADVERTENCIA DE PRIVILEGIOS]
    echo   No estas ejecutando esta herramienta como ADMINISTRADOR.
    echo   Algunas funciones de red, auditoria y reparacion del sistema fallaran.
    echo   Cierra esta ventana, haz clic derecho en el archivo y "Ejecutar como administrador".
    echo ========================================================================================
    pause
    color 0B
)

:MENU
cls
echo ========================================================================================
echo    _     _____  ____        ___    ____  _____     _____ ___ 
echo   ^| ^|   / _ \ \/ /\ \      / / \  ^|  _ \^| ____^|   ^|_   _^|_ _^|
echo   ^| ^|  ^| ^| ^| \  /  \ \ /\ / / _ \ ^| ^|_) ^|  _^|       ^| ^|  ^| ^| 
echo   ^| ^|__^| ^|_^| /  \   \ V  V / ___ \^|  _ ^<^| ^|___      ^| ^|  ^| ^| 
echo   ^|_____\___/_/\_\   \_/\_/_/   \_\_^| \_\_____^|     ^|_^| ^|___^|
echo                                     Herramienta Oficial de Soporte e Infraestructura v2.3
echo ========================================================================================
echo   Equipo: %COMPUTERNAME%       Usuario: %USERNAME%       Fecha: %DATE%
echo ========================================================================================
echo.
echo   [RED Y CONECTIVIDAD]
echo   1. Informacion completa de Red (IP local, Publica, MAC, DNS)
echo   2. Reparar Red (Flush DNS, Reset Winsock, Renovar IP)
echo   3. Test de conectividad (Ping continuo / Tracert / Probar puerto remoto)
echo   4. Conexiones activas con NOMBRE DE PROCESO (.exe) y Puertos
echo.
echo   [MANTENIMIENTO Y SOLUCION DE FALLOS]
echo   5. Limpieza profunda de temporales (Usuario, Sistema, Prefetch)
echo   6. Destrabar Cola de Impresion (Reiniciar Spooler y borrar atascados)
echo   7. Reparar Windows Update (Reiniciar servicios y limpiar cache)
echo   8. Reparar sistema Windows (SFC /SCANNOW y DISM RestoreHealth)
echo   9. Actualizar politicas de grupo (GPUPDATE /FORCE)
echo.
echo   [AUDITORIA, SEGURIDAD E INVENTARIO LOXWARE]
echo   10. Resumen de Hardware, Serie BIOS y Clave Original Windows
echo   11. Auditoria de Seguridad (Administradores locales, Firewall, BitLocker)
echo   12. Generar Reporte de Salud de Bateria (Laptops)
echo   13. Exportar Reporte Completo de Auditoria LOXWARE al Escritorio (.txt)
echo.
echo   [UTILIDADES RAPIDAS]
echo   14. Reiniciar Explorador de Windows (Barra de tareas congelada)
echo   15. Abrir consolas (Dispositivos / Eventos / Servicios / Discos)
echo.
echo   0. Salir de LOXWARE TI
echo ========================================================================================
set "opcion="
set /p opcion="[LOXWARE TI] Selecciona una opcion [0-15]: "

if "%opcion%"=="1" goto INFO_RED
if "%opcion%"=="2" goto REPARAR_RED
if "%opcion%"=="3" goto TEST_RED
if "%opcion%"=="4" goto NETSTAT_PRO
if "%opcion%"=="5" goto LIMPIAR_TEMP
if "%opcion%"=="6" goto FIX_PRINTER
if "%opcion%"=="7" goto FIX_UPDATE
if "%opcion%"=="8" goto REPARAR_WIN
if "%opcion%"=="9" goto GP_UPDATE
if "%opcion%"=="10" goto INFO_HW
if "%opcion%"=="11" goto AUDIT_SEC
if "%opcion%"=="12" goto BATERIA
if "%opcion%"=="13" goto EXPORTAR_REPORTE
if "%opcion%"=="14" goto RESTART_EXPLORER
if "%opcion%"=="15" goto CONSOLAS
if "%opcion%"=="0" exit

echo [LOXWARE TI] Opcion no valida. Intenta de nuevo.
timeout /t 2 >nul
goto MENU

:: ==============================================================================
:: FUNCIONES DEL SCRIPT - LOXWARE TI
:: ==============================================================================

:INFO_RED
cls
echo === [LOXWARE TI] INFORMACION DE RED DETALLADA ===
echo.
ipconfig /all | findstr /R /C:"Adaptador" /C:"Adapter" /C:"IPv4" /C:"Subred" /C:"Subnet" /C:"Puerta" /C:"Gateway" /C:"DNS" /C:"sica" /C:"Physical"
echo.
echo === IP PUBLICA ACTUAL ===
curl -s ifconfig.me
echo.
echo.
pause
goto MENU

:REPARAR_RED
cls
echo === [LOXWARE TI] REINICIANDO CONFIGURACION DE RED ===
echo.
ipconfig /release >nul
echo [1/4] IP liberada.
ipconfig /flushdns
echo [2/4] Cache DNS limpia.
ipconfig /renew >nul
echo [3/4] IP renovada.
netsh winsock reset >nul
netsh int ip reset >nul
echo [4/4] Winsock y TCP/IP restablecidos.
echo.
echo [LOXWARE TI] Listo. Reinicia el equipo si el problema persiste.
pause
goto MENU

:TEST_RED
cls
echo === [LOXWARE TI] DIAGNOSTICO DE RED ===
echo 1. Ping continuo a Google (8.8.8.8)
echo 2. Trazar ruta (Tracert) a un destino
echo 3. Probar si un puerto esta abierto en un servidor (Ej: 1433, 3389, 443)
echo 4. Volver al menu principal
echo.
set "subred="
set /p subred="Elige una prueba [1-4]: "
if "%subred%"=="1" (
    echo Presiona Ctrl+C para detener...
    ping 8.8.8.8 -t
)
if "%subred%"=="2" (
    set /p destino="Ingresa IP o dominio (ej. google.com): "
    tracert %destino%
)
if "%subred%"=="3" (
    set /p host="Ingresa IP o dominio del servidor: "
    set /p puerto="Ingresa el numero de puerto (ej. 3389): "
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Test-NetConnection -ComputerName '%host%' -Port %puerto%"
)
pause
goto MENU

:NETSTAT_PRO
cls
echo === [LOXWARE TI] CONEXIONES ACTIVAS CON NOMBRE DE PROCESO ===
echo Analizando procesos en red...
echo.
set "PS_NET=%TEMP%\loxware_net_%RANDOM%.ps1"
(
    echo Get-NetTCPConnection -State Established,Listen ^| Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,State,@{Name='Proceso';Expression={^(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue^).ProcessName}},OwningProcess ^| Sort-Object State,LocalPort ^| Format-Table -AutoSize
) > "%PS_NET%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_NET%"
del /f /q "%PS_NET%" >nul 2>&1
echo.
pause
goto MENU

:LIMPIAR_TEMP
cls
echo === [LOXWARE TI] LIMPIANDO ARCHIVOS TEMPORALES ===
del /s /f /q "%TEMP%\*.*" >nul 2>&1
for /d %%p in ("%TEMP%\*.*") do rmdir "%%p" /s /q >nul 2>&1
del /s /f /q "C:\Windows\Temp\*.*" >nul 2>&1
for /d %%p in ("C:\Windows\Temp\*.*") do rmdir "%%p" /s /q >nul 2>&1
del /s /f /q "C:\Windows\Prefetch\*.*" >nul 2>&1
echo [LOXWARE TI] Limpieza completada con exito.
pause
goto MENU

:FIX_PRINTER
cls
echo === [LOXWARE TI] REPARANDO COLA DE IMPRESION ===
echo Deteniendo servicio Spooler...
net stop spooler /y >nul
echo Eliminando trabajos atascados...
del /Q /F /S "%systemroot%\System32\Spool\Printers\*.*" >nul 2>&1
echo Iniciando servicio Spooler...
net start spooler >nul
echo [LOXWARE TI] Cola de impresion restablecida correctamente.
pause
goto MENU

:FIX_UPDATE
cls
echo === [LOXWARE TI] REPARANDO COMPONENTES DE WINDOWS UPDATE ===
echo Deteniendo servicios...
net stop wuauserv >nul 2>&1
net stop cryptSvc >nul 2>&1
net stop bits >nul 2>&1
net stop msiserver >nul 2>&1
echo Renombrando carpetas de cache...
ren C:\Windows\SoftwareDistribution SoftwareDistribution.old_%RANDOM% >nul 2>&1
ren C:\Windows\System32\catroot2 catroot2.old_%RANDOM% >nul 2>&1
echo Reiniciando servicios...
net start wuauserv >nul 2>&1
net start cryptSvc >nul 2>&1
net start bits >nul 2>&1
net start msiserver >nul 2>&1
echo [LOXWARE TI] Windows Update restablecido. Intenta buscar actualizaciones ahora.
pause
goto MENU

:REPARAR_WIN
cls
echo === [LOXWARE TI] REPARACION DE IMAGEN Y ARCHIVOS DEL SISTEMA ===
echo [Paso 1/2] Ejecutando DISM RestoreHealth...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo [Paso 2/2] Ejecutando SFC /SCANNOW...
sfc /scannow
pause
goto MENU

:GP_UPDATE
cls
echo === [LOXWARE TI] ACTUALIZANDO POLITICAS DE GRUPO ===
gpupdate /force
pause
goto MENU

:INFO_HW
cls
echo === [LOXWARE TI] INVENTARIO DE HARDWARE Y LICENCIA ===
echo Consultando hardware del equipo...
echo.
set "PS_HW=%TEMP%\loxware_hw_%RANDOM%.ps1"
(
    echo try {
    echo     $cs = Get-CimInstance Win32_ComputerSystem
    echo     $os = Get-CimInstance Win32_OperatingSystem
    echo     $cpu = Get-CimInstance Win32_Processor
    echo     $bios = Get-CimInstance Win32_BIOS
    echo     $lic = ^(Get-CimInstance SoftwareLicensingService^).OA3xOriginalProductKey
    echo     Write-Host '--- SISTEMA Y MEMORIA ---' -ForegroundColor Cyan
    echo     Write-Host ^('Equipo: ' + $cs.Name + ' ^(' + $cs.Manufacturer + ' ' + $cs.Model + '^)'^)
    echo     Write-Host ^('SO: ' + $os.Caption + ' ^(Compilacion ' + $os.BuildNumber + '^)'^)
    echo     Write-Host ^('RAM Total: ' + [math]::Round^($cs.TotalPhysicalMemory / 1GB, 2^) + ' GB'^)
    echo     Write-Host ''
    echo     Write-Host '--- PROCESADOR ---' -ForegroundColor Cyan
    echo     $cpu ^| ForEach-Object { Write-Host $_.Name }
    echo     Write-Host ''
    echo     Write-Host '--- NUMERO DE SERIE ^(SERVICE TAG^) ---' -ForegroundColor Cyan
    echo     Write-Host $bios.SerialNumber
    echo     Write-Host ''
    echo     Write-Host '--- CLAVE ORIGINAL DE WINDOWS ^(OEM/BIOS^) ---' -ForegroundColor Cyan
    echo     if ^($lic^) { Write-Host $lic } else { Write-Host 'No encontrada en BIOS ^(Licencia Digital o Volumen^)' }
    echo     Write-Host ''
    echo     Write-Host '--- DISCOS FISICOS ---' -ForegroundColor Cyan
    echo     Get-CimInstance Win32_DiskDrive ^| Select-Object Model, @{Name='Capacidad_GB';Expression={[math]::Round^($_.Size / 1GB, 2^)}}, Status ^| Format-Table -AutoSize
    echo } catch {
    echo     Write-Host "Error consultando hardware: $_" -ForegroundColor Red
    echo }
) > "%PS_HW%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_HW%"
del /f /q "%PS_HW%" >nul 2>&1
echo.
pause
goto MENU

:AUDIT_SEC
cls
echo === [LOXWARE TI] AUDITORIA RAPIDA DE SEGURIDAD ===
echo.
echo --- USUARIOS EN EL GRUPO ADMINISTRADORES ---
net localgroup Administradores 2>nul
net localgroup Administrators 2>nul
echo.
echo --- ESTADO DEL FIREWALL DE WINDOWS ---
netsh advfirewall show allprofiles state
echo.
echo --- ESTADO DE BITLOCKER ---
manage-bde -status C: 2>nul | findstr /C:"Estado de la" /C:"Conversion Status" /C:"Porcentaje" /C:"Percentage"
echo.
pause
goto MENU

:BATERIA
cls
set "BAT_FILE=%USERPROFILE%\Desktop\LOXWARE_Bateria_%COMPUTERNAME%.html"
echo [LOXWARE TI] Generando reporte de salud de bateria...
powercfg /batteryreport /output "%BAT_FILE%"
if exist "%BAT_FILE%" (
    echo Reporte guardado en el Escritorio. Abriendo en el navegador...
    start "" "%BAT_FILE%"
) else (
    echo Este equipo no tiene bateria detectada (PC de escritorio).
)
pause
goto MENU

:EXPORTAR_REPORTE
cls
set "ARCHIVO=%USERPROFILE%\Desktop\LOXWARE_Auditoria_%COMPUTERNAME%.txt"
set "PS_REP=%TEMP%\loxware_rep_%RANDOM%.ps1"
echo [LOXWARE TI] Generando reporte completo en el Escritorio...
(
    echo Write-Output "========================================================"
    echo Write-Output "REPORTE OFICIAL DE AUDITORIA - LOXWARE TI"
    echo Write-Output "Fecha: $(Get-Date)"
    echo Write-Output "========================================================"
    echo Write-Output ""
    echo Write-Output "[SERIE BIOS]"
    echo ^(Get-CimInstance Win32_BIOS^).SerialNumber
    echo Write-Output ""
    echo Write-Output "[DISCOS]"
    echo Get-CimInstance Win32_DiskDrive ^| Select-Object Model, @{Name='GB';Expression={[math]::Round^($_.Size/1GB,2^)}}, Status ^| Format-Table -AutoSize
    echo Write-Output "[PROGRAMAS INSTALADOS]"
    echo Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Wow6432Node\Windows\CurrentVersion\Uninstall\* ^| Where-Object { $_.DisplayName } ^| Select-Object DisplayName, DisplayVersion ^| Sort-Object DisplayName ^| Format-Table -AutoSize
) > "%PS_REP%"

(
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_REP%"
    echo.
    echo [SISTEMA COMPLETO]
    systeminfo
    echo.
    echo [RED]
    ipconfig /all
    echo.
    echo [ADMINISTRADORES LOCALES]
    net localgroup Administradores 2>nul
    net localgroup Administrators 2>nul
) > "%ARCHIVO%" 2>&1

del /f /q "%PS_REP%" >nul 2>&1
echo [LOXWARE TI] Reporte guardado en: %ARCHIVO%
pause
goto MENU

:RESTART_EXPLORER
cls
taskkill /f /im explorer.exe >nul
start explorer.exe
echo [LOXWARE TI] Explorador reiniciado.
timeout /t 2 >nul
goto MENU

:CONSOLAS
cls
echo === [LOXWARE TI] CONSOLAS DE ADMINISTRACION ===
echo 1. Administrador de Dispositivos (devmgmt.msc)
echo 2. Visor de Eventos (eventvwr.msc)
echo 3. Servicios de Windows (services.msc)
echo 4. Administrador de Discos (diskmgmt.msc)
echo 5. Volver
set "cons="
set /p cons="Selecciona consola [1-5]: "
if "%cons%"=="1" start devmgmt.msc
if "%cons%"=="2" start eventvwr.msc
if "%cons%"=="3" start services.msc
if "%cons%"=="4" start diskmgmt.msc
goto MENU
