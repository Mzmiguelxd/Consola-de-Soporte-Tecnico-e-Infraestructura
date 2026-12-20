# LOXWARE TI v2.3 — Consola de Soporte Técnico e Infraestructura

Herramienta portátil en **Batch + PowerShell** sin dependencias externas, diseñada para centralizar diagnósticos, mantenimiento preventivo/correctivo y auditorías rápidas en entornos Windows (Soporte TI N1/N2 e Infraestructura).

<!-- Para mostrar una captura del menú principal, guarda tu imagen como assets/menu.png y quita este comentario:
![Menú principal LOXWARE TI v2.3](assets/menu.png)
-->

---

## Características principales

La consola verifica automáticamente si cuenta con privilegios de Administrador al iniciarse y organiza **15 módulos** en 4 bloques operativos:

### 1. Red y Conectividad
1. **Información completa de Red:** IP local (IPv4), máscara de subred, puerta de enlace, DNS, dirección MAC e IP pública (`ifconfig.me`).
2. **Reparación de Red:** liberación y renovación de IP (`release`/`renew`), limpieza de caché DNS (`flushdns`) y restablecimiento de Winsock y pila TCP/IP.
3. **Test de Conectividad:** ping continuo (`8.8.8.8`), trazado de ruta (`tracert`) y prueba de puertos remotos mediante PowerShell (`Test-NetConnection`, ej. 1433, 3389, 443).
4. **Conexiones activas con proceso real:** lista puertos y conexiones en estado `Established` y `Listen` cruzados con el nombre del proceso (`.exe`) y su PID.

### 2. Mantenimiento y Solución de Fallos
5. **Limpieza profunda de temporales:** depura `%TEMP%`, `C:\Windows\Temp` y `C:\Windows\Prefetch`.
6. **Destrabe de Cola de Impresión:** detiene el servicio `Spooler`, elimina trabajos atascados y reinicia el servicio.
7. **Reparación de Windows Update:** detiene servicios asociados (`wuauserv`, `cryptSvc`, `bits`, `msiserver`), renombra las carpetas de caché (`SoftwareDistribution` y `catroot2`) y reinicia los servicios.
8. **Reparación de imagen y sistema Windows:** ejecuta `DISM /Online /Cleanup-Image /RestoreHealth` seguido de `sfc /scannow`.
9. **Actualización de Políticas de Grupo:** ejecuta `gpupdate /force`.

### 3. Auditoría, Seguridad e Inventario LOXWARE
10. **Inventario de Hardware y Licencia:** obtiene fabricante, modelo, compilación del SO, RAM total, procesador, número de serie BIOS (Service Tag), clave original OEM en BIOS y estado/capacidad de discos físicos.
11. **Auditoría rápida de Seguridad:** verifica integrantes del grupo local de Administradores (en español e inglés), estado del Firewall de Windows en todos los perfiles y estado de cifrado BitLocker en `C:`.
12. **Reporte de Salud de Batería:** genera y abre automáticamente el informe HTML oficial (`powercfg /batteryreport`) en el Escritorio para laptops.
13. **Exportación de Reporte Completo de Auditoría:** genera un archivo `.txt` en el Escritorio (`LOXWARE_Auditoria_<EQUIPO>.txt`) con serie BIOS, discos, programas instalados, `systeminfo`, `ipconfig /all` y administradores locales.

### 4. Utilidades Rápidas
14. **Reinicio del Explorador de Windows:** reinicia `explorer.exe` ante bloqueos de la barra de tareas.
15. **Acceso rápido a consolas MMC:** abre directamente Administrador de Dispositivos (`devmgmt.msc`), Visor de Eventos (`eventvwr.msc`), Servicios (`services.msc`) y Administrador de Discos (`diskmgmt.msc`).

---

## Requisitos

- **Sistema operativo:** Windows 10 o Windows 11.
- **Permisos:** Cuenta con privilegios de **Administrador** (necesarios para reparación de red, Windows Update, DISM/SFC, Spooler, BitLocker y limpieza de temporales del sistema).
- **Dependencias externas:** Ninguna (usa utilidades nativas de Windows, PowerShell y `curl`).

---

## Uso rápido

1. Descarga o clona este repositorio:
   ```bash
   git clone https://github.com/Mzmiguelxd/consola-de-soporte-t-cnico-e-infraestructura.git
   ```
2. Ubica el archivo `LOXWARE_IT_Tool.bat`.
3. Haz **clic derecho** sobre el archivo y selecciona **Ejecutar como administrador**.
4. Selecciona el número de módulo deseado (`1` a `15`) y sigue las indicaciones en pantalla.

---

## Buenas prácticas y privacidad

- Los reportes generados por las opciones **1**, **10**, **12** y **13** contienen datos sensibles del equipo (IP pública, número de serie BIOS, clave OEM, usuarios locales). **No subas esos reportes a repositorios públicos.**
- El archivo `.gitignore` incluido bloquea automáticamente los archivos de auditoría y reportes generados localmente por la herramienta.

---

## Estructura del repositorio

```text
.
├── LOXWARE_IT_Tool.bat   # Consola principal (v2.3)
├── README.md             # Documentación del proyecto
├── LICENSE               # Licencia MIT
├── .gitignore            # Exclusión de reportes y archivos temporales
└── assets/               # Carpeta para capturas de pantalla (ej. menu.png)
```

---

## Autor

**Miguel Angel Portal Lopez**  
Técnico en Desarrollo de Sistemas | Estudiante de Ingeniería de Sistemas (UNAC) | Fundador de **Loxware**

- GitHub: [github.com/Mzmiguelxd](https://github.com/Mzmiguelxd)
- Web: [loxware.page.gd](https://loxware.page.gd/)
- Contacto: `m_portallopez@outlook.com`

---

## Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Consulta el archivo [LICENSE](LICENSE) para más detalles.
