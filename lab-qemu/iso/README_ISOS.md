# Guía de Descarga de Imágenes ISO para el Laboratorio QEMU
**UNISITE - Ingeniería en Sistemas Computacionales**  
**Docente:** ING. Juan Carlos Arreola López  

Este directorio (`lab-qemu/iso/`) está destinado a contener los archivos de imagen ISO necesarios para la instalación inicial de los dos sistemas operativos y los controladores de rendimiento.

---

## 📥 Archivos Requeridos y Nombres Exactos

| Sistema / Componente | Nombre Esperado en esta Carpeta | Tamaño Aprox. | Enlace Oficial de Descarga |
| :--- | :--- | :--- | :--- |
| **Arch Linux Server** | `archlinux.iso` | ~1.1 GB | [Mirror Oficial Arch Linux](https://archlinux.org/download/) |
| **Windows 10 Client** | `windows10.iso` | ~6.7 GB | [Microsoft Software Download](https://www.microsoft.com/es-es/software-download/windows10ISO) |
| **Drivers VirtIO Windows**| `virtio-win.iso` | ~600 MB | [Fedora VirtIO Win Stable](https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso) |

---

## ⚡ Comandos Rápidos para Descargar desde la Terminal

Si dispone de conexión a Internet y desea descargarlos directamente desde la consola, ejecute los siguientes comandos dentro de esta carpeta (`lab-qemu/iso/`):

### 1. Descarga de Arch Linux (ISO Oficial):
```bash
cd /home/carlosarreola/sources/prueba/lab-qemu/iso
curl -L -o archlinux.iso https://geo.mirror.pkgbuild.com/iso/latest/archlinux-x86_64.iso
```

### 2. Descarga de Controladores VirtIO para Windows (Recomendado para Red y Disco Rápido):
```bash
cd /home/carlosarreola/sources/prueba/lab-qemu/iso
curl -L -o virtio-win.iso https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso
```

### 3. Imagen ISO de Windows 10:
Debido a que Microsoft genera enlaces de descarga temporales con tokens de sesión que expiran a las 24 horas:
1. Abra el portal oficial de Microsoft en su navegador:  
   👉 [Descargar imagen de disco de Windows 10 (ISO)](https://www.microsoft.com/es-es/software-download/windows10ISO)
2. Seleccione la edición **Windows 10 (multi-edition ISO)** y el idioma **Español (o Español México)**.
3. Descargue la versión de **64 bits**.
4. Una vez descargada en su máquina, copie o mueva el archivo descargado a esta carpeta con el nombre exacto `win10.iso`:
   ```bash
   cp /ruta/donde/se/descargo/Win10_*.iso /home/carlosarreola/sources/prueba/lab-qemu/iso/win10.iso
   ```

---

## 🔍 Verificación
Una vez colocados los archivos, ejecute:
```bash
ls -lh /home/carlosarreola/sources/prueba/lab-qemu/iso/
```
Los scripts de QEMU detectarán automáticamente las ISOs y arrancarán desde ellas durante la fase de instalación. Una vez instalado el sistema en el disco virtual (`.qcow2`), los scripts priorizan el arranque desde el disco duro.
