# Entorno Portable QEMU / KVM para Laboratorio de Servidores
### Servidor Arch Linux + Cliente Windows 10
**UNISITE - Universidad Especializada en Tecnología**  
**Facultad:** Ingeniería en Sistemas Computacionales  
**Docente Titular:** **ING. Juan Carlos Arreola López**  

---

## 1. Arquitectura del Laboratorio Virtualizado

Este entorno ha sido diseñado específicamente para ser **100% portable y autónomo**, sin requerir privilegios de superusuario (`root`/`sudo`) para crear interfaces TAP o puentes de red en el host.

```
       [ EQUIPO FÍSICO / HOST (Linux) ]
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
          Multicast Socket: 230.0.0.1:1234
          (Interconexión directa de pruebas L2)
```

---

## 2. Estructura de Carpetas

```
lab-qemu/
├── config.env          # Variables globales (RAM, CPU, puertos y rutas)
├── menu.sh             # Panel de control interactivo por menú TUI
├── start_arch.sh       # Script de arranque del Servidor Arch Linux
├── start_win10.sh      # Script de arranque del Cliente Windows 10
├── start_all.sh        # Lanzador concurrente para ambas máquinas
├── stop_all.sh         # Script de detención limpia o forzada
├── disks/              # Imágenes de disco virtual dinámicas (.qcow2)
├── iso/                # Directorio para colocar las imágenes ISO
│   └── README_ISOS.md  # Enlaces oficiales e instrucciones de descarga
├── nvram/              # Variables persistentes UEFI (OVMF)
└── logs/               # Registro de ejecución de las máquinas
```

---

## 3. Guía de Uso Rápido

### Paso 1: Acceder al directorio
```bash
cd /home/carlosarreola/sources/prueba/lab-qemu
```

### Paso 2: Ejecutar el Menú de Control
```bash
./menu.sh
```

El menú interactivo detectará el estado de las máquinas virtuales y de las imágenes ISO, ofreciendo opciones para iniciar las máquinas en modo normal o en **modo instalación**.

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
