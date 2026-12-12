# Entorno Portable QEMU / KVM para Laboratorio de Servidores
### Servidor Arch Linux + Cliente Windows 10
**UNISITE - Universidad Especializada en Tecnología**  
**Facultad:** Ingeniería en Sistemas Computacionales  
**Docente Titular:** **ING. Juan Carlos Arreola López**  

---

## 1. Arquitectura del Laboratorio Virtualizado

Este entorno ha sido diseñado para ser **portable y autónomo**, sin requerir privilegios de superusuario (`root`/`sudo`) para crear interfaces TAP o puentes de red en el host. Funciona en **Linux (KVM)** y en **Windows (QEMU portable / WHPX o TCG)**.

```
     [ EQUIPO FÍSICO / HOST (Linux o Windows) ]
                     │
    ┌────────────────┴────────────────┐
    │                                 │
    ▼ (NAT / SLIRP + Port Forward)    ▼ (NAT / SLIRP + RDP)
[ VM 1: Arch Linux Server ]      [ VM 2: Windows 10 Client ]
  - RAM: 2048 MB                   - RAM: 4096 MB
  - Disco: 40 GB QCOW2             - Disco: 60 GB QCOW2
  - IP LAN: 192.168.100.10/24      - IP LAN: 192.168.100.20/24
    │                                 │
    └───────────[ RED PRIVADA ]───────┘
       Socket TCP local 127.0.0.1:12345
          (Interconexión directa entre VMs)
```

---

## 2. Estructura de Carpetas

```
lab-qemu/
├── config.env          # Variables globales (RAM, CPU, puertos y rutas) - usado por scripts .sh
├── menu.sh             # Panel de control interactivo (Linux)
├── menu.bat            # Panel de control interactivo (Windows)
├── start_arch.sh       # Arranque Servidor Arch Linux (Linux/KVM)
├── start_arch.bat      # Arranque Servidor Arch Linux (Windows/QEMU portable)
├── start_win10.sh      # Arranque Cliente Windows 10 (Linux/KVM)
├── start_win10.bat     # Arranque Cliente Windows 10 (Windows/QEMU portable)
├── start_all.sh        # Lanzador concurrente de ambas máquinas (Linux)
├── stop_all.sh         # Detención limpia o forzada (Linux)
├── qemu-win/           # (Opcional) Binarios QEMU portable para Windows
├── disks/              # Imágenes de disco virtual dinámicas (.qcow2)
├── iso/                # Directorio para colocar las imágenes ISO
│   └── README_ISOS.md  # Enlaces oficiales e instrucciones de descarga
├── nvram/              # Variables persistentes UEFI (OVMF/edk2)
└── logs/               # Registro de ejecución de las máquinas
```

---

## 3. Guía de Uso Rápido

### En Linux (host con KVM)
```bash
cd lab-qemu
./menu.sh
```

### En Windows (host con QEMU portable)
1. Coloca QEMU portable en `lab-qemu\qemu-win\` (debe existir `qemu-win\qemu-system-x86_64.exe`).
2. Ejecuta `menu.bat` (doble clic o desde terminal).
3. Opciones disponibles: Arch Linux (normal/instalación) y Windows 10 (normal/instalación).

El menú ofrece iniciar las máquinas en modo normal o en **modo instalación** (`--install`).

### Nota sobre UEFI/BIOS (importante)
- **Linux (`start_arch.sh`)**: arranca en **UEFI** (OVMF) cuando está disponible.
- **Windows (`start_arch.bat`)**: arranca en **BIOS/SeaBIOS** (modo portable, sin NVRAM OVMF dedicada).
- **La instalación y el arranque deben usar el mismo modo.** Si instalas Arch en UEFI y luego lo botas en BIOS (o al revés), no cargará (“No bootable device” / shell UEFI).
- Recomendación en Windows: instalar Arch en modo **BIOS/Legacy**. En Linux: instalar en **UEFI** (como indica el manual).

---

## 4. Redirección de Puertos al Equipo Host

Para comodidad del administrador, los servicios del Servidor Arch Linux también son accesibles directamente desde el navegador o terminal de la máquina física anfitriona:

| Servicio | Puerto en el Host (Tu PC) | Puerto en la VM Arch | Ejemplo de Conexión |
| :--- | :--- | :--- | :--- |
| **SSH** | `2222` | `22` | `ssh adminlab@localhost -p 2222` |
| **HTTP (Web)** | `8080` | `80` | `http://localhost:8080` |
| **HTTPS (SSL)**| `8443` | `443` | `https://localhost:8443` |
| **FTP Control**| `2121` | `21` | `ftp://localhost:2121` |
| **Samba (SMB)**| `4445` | `445` | `smb://localhost:4445` |
| **Win10 RDP**  | `33890`| `3389`| `localhost:33890` (Remote Desktop) |

---

## 5. Configuración de IP en la Red Interna (Ambas VMs)

Una vez encendidas ambas máquinas, configure la segunda interfaz de red (`ens4` o `eth1` en Arch; la segunda tarjeta en Windows):

* **En Arch Linux:**
  ```bash
  sudo ip addr add 192.168.100.10/24 dev ens4
  sudo ip link set dev ens4 up
  ```

* **En Windows 10:**
  * Dirección IP: `192.168.100.20`
  * Máscara de subred: `255.255.255.0`
  * Puerta de enlace: (dejar en blanco para la red interna)

### Pruebas de Interoperabilidad desde Windows:
1. **Web:** Abrir navegador e ir a `http://192.168.100.10`
2. **FTP:** Abrir FileZilla y conectar a `192.168.100.10` con el usuario `ftpuser1`
3. **Samba:** Presionar `Win + R` y escribir `\\192.168.100.10\Publico_Unisite` y `\\192.168.100.10\Sistemas_Privado`

---

## 👨‍🏫 Acreditación Docente
**ING. Juan Carlos Arreola López**  
*Universidad UNISITE — Facultad de Ingeniería en Sistemas Computacionales*
