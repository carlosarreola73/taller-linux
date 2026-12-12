# Laboratorio: Instalación de Arch Linux Server desde Cero
**Institución:** UNISITE - Universidad Especializada en Tecnología  
**Carrera:** Ingeniería en Sistemas Computacionales  
**Docente:** ING. Juan Carlos Arreola López  
**Nivel:** Avanzado / Servidores Linux  

---

## 1. Introducción y Objetivos Didácticos

El propósito de esta práctica es realizar la instalación y puesta en marcha de un servidor base con **Arch Linux** optimizado para entornos de servicios empresariales. A diferencia de distribuciones con instaladores gráficos automatizados, el despliegue manual de Arch Linux fomenta en el estudiante de Ingeniería en Sistemas:

1. Comprensión granular de la jerarquía del sistema de archivos Linux (FHS).
2. Manejo de esquemas de particionado GPT bajo estándar UEFI.
3. Configuración y compilación inicial del kernel e initramfs (`mkinitcpio`).
4. Implementación del cargador de arranque GRUB en modo EFI.
5. Configuración nativa de red con `systemd-networkd` y resolución DNS con `systemd-resolved`.
6. Endurecimiento inicial de acceso mediante cuentas administrativas (`sudo`) y demonio SSH (`sshd`).

---

## 2. Requerimientos Previos y Topología

### 2.1 Especificaciones de la Máquina Virtual / Servidor Físico
* **Arquitectura:** x86_64 con soporte UEFI habilitado.
* **Memoria RAM:** Mínimo 2048 MB (Recomendado 4096 MB).
* **Almacenamiento:** Mínimo 40 GB (Disco virtual o físico `/dev/sda` o `/dev/vda`).
* **Adaptador de Red:** Conexión puente (Bridged) o Red Interna con salida a Internet.
* **Medio de Instalación:** Imagen ISO oficial de Arch Linux (montada en boot).

---

## 3. Guía Paso a Paso de Instalación

### Paso 1: Verificación de Modo de Arranque (UEFI)
Al iniciar la imagen en vivo de Arch Linux, verifique que el sistema haya arrancado en modo UEFI comprobando la existencia de las variables EFI:

```bash
ls /sys/firmware/efi/efivars
```
*Si el directorio existe y muestra variables, el arranque es UEFI.*

### Paso 2: Configuración del Teclado y Fuente
Configure la distribución de teclado en español:

```bash
loadkeys es
# Para distribución latinoamericana:
# loadkeys la-latin1
```

### Paso 3: Verificación y Sincronización de Red
Verifique conectividad hacia la puerta de enlace e Internet:

```bash
ip link
ping -c 3 archlinux.org
```

Sincronice el reloj del sistema mediante NTP:

```bash
timedatectl set-ntp true
timedatectl status
```

---

### Paso 4: Esquema de Particionado de Disco (GPT)
Identifique el disco de destino:

```bash
lsblk
```
Asumiendo que el disco es `/dev/sda`, crearemos la siguiente tabla GPT:

| Partición | Tamaño | Tipo | Punto de Montaje | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/sda1` | 512 MiB | EFI System Partition (ESP) | `/boot` | Arranque UEFI |
| `/dev/sda2` | 4 GiB | Linux Swap | `[SWAP]` | Memoria de intercambio |
| `/dev/sda3` | Resto (aprox. 35+ GiB) | Linux Root (x86-64) | `/` | Sistema raíz (ext4) |

Ejecute `fdisk` o `cfdisk` para particionar:

```bash
cfdisk /dev/sda
```
*Seleccione etiqueta `gpt`, cree las particiones según la tabla anterior y guarde los cambios (`Write`).*

---

### Paso 5: Formateo de Sistemas de Archivos y Activación de Swap

1. **Partición EFI (FAT32):**
   ```bash
   mkfs.fat -F32 /dev/sda1
   ```

2. **Partición Swap:**
   ```bash
   mkswap /dev/sda2
   swapon /dev/sda2
   ```

3. **Partición Raíz (ext4):**
   ```bash
   mkfs.ext4 -L ARCH_SERVER /dev/sda3
   ```

---

### Paso 6: Montaje de las Particiones
Monte la raíz en `/mnt` y la partición EFI en `/mnt/boot`:

```bash
mount /dev/sda3 /mnt
mkdir -p /mnt/boot
mount /dev/sda1 /mnt/boot
```

Verifique los puntos de montaje:
```bash
lsblk
```

---

### Paso 7: Instalación del Sistema Base (`pacstrap`)
Descargue e instale los paquetes base esenciales del servidor:

```bash
pacstrap /mnt base linux linux-firmware base-devel nano vim sudo networkmanager openssh
```

*(Si se requiere optimización para CPU Intel o AMD, incluya `intel-ucode` o `amd-ucode` según corresponda).*

---

### Paso 8: Generación del Archivo de Puntos de Montaje (`fstab`)
Genere el archivo `/etc/fstab` empleando UUIDs persistentes:

```bash
genfstab -U /mnt >> /mnt/etc/fstab
```

Compruebe la consistencia del archivo generado:
```bash
cat /mnt/etc/fstab
```

---

### Paso 9: Ingreso al Entorno Chroot
Transfiera el control al nuevo sistema instalado:

```bash
arch-chroot /mnt
```

---

### Paso 10: Configuración Regional y Zona Horaria

1. **Configurar Zona Horaria (México Central):**
   ```bash
   ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime
   hwclock --systohc
   ```

2. **Generar Locales:**
   Edite `/etc/locale.gen` y descomente:
   ```text
   en_US.UTF-8 UTF-8
   es_MX.UTF-8 UTF-8
   ```
   Genere los locales:
   ```bash
   locale-gen
   ```

3. **Fijar idioma del sistema:**
   ```bash
   echo "LANG=es_MX.UTF-8" > /etc/locale.conf
   echo "KEYMAP=es" > /etc/vconsole.conf
   ```

---

### Paso 11: Configuración del Nombre de Host y Red

1. **Definir Hostname:**
   ```bash
   echo "srv-unisite" > /etc/hostname
   ```

2. **Configurar archivo `/etc/hosts`:**
   ```text
   127.0.0.1   localhost
   ::1         localhost
   127.0.1.1   srv-unisite.localdomain srv-unisite
   ```

3. **Habilitar el servicio de Red:**
   ```bash
   systemctl enable NetworkManager
   ```

---

### Paso 12: Contraseña de Root y Creación del Usuario Administrador

1. **Asignar contraseña al superusuario `root`:**
   ```bash
   passwd
   ```

2. **Crear usuario docente/administrador (`adminlab`):**
   ```bash
   useradd -m -g users -G wheel,storage,power -s /bin/bash adminlab
   passwd adminlab
   ```

3. **Otorgar privilegios sudo:**
   Ejecute `visudo` (o `EDITOR=nano visudo`) y descomente la línea del grupo wheel:
   ```text
   %wheel ALL=(ALL:ALL) ALL
   ```

---

### Paso 13: Instalación y Configuración del Gestor de Arranque (GRUB UEFI)

1. **Instalar paquetes de arranque:**
   ```bash
   pacman -S --noconfirm grub efibootmgr
   ```

2. **Instalar GRUB en la partición ESP:**
   ```bash
   grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB_UNISITE
   ```

3. **Generar la configuración principal:**
   ```bash
   grub-mkconfig -o /boot/grub/grub.cfg
   ```

---

### Paso 14: Activación del Demonio SSH
Habilite el servicio de acceso remoto para administrar el servidor desde la estación cliente:

```bash
systemctl enable sshd
```

---

### Paso 15: Salida del Entorno y Reinicio

```bash
exit
umount -R /mnt
swapoff -a
reboot
```

*Retire el medio de instalación virtual o USB y permita que el sistema arranque desde el disco duro.*

---

## 4. Verificación Post-Instalación
Inicie sesión con el usuario `adminlab` y valide:

```bash
uname -r
hostnamectl
ip addr show
sudo systemctl status sshd
```

¡El servidor base Arch Linux se encuentra completamente desplegado, securizado y listo para la instalación de los servicios Web, FTP y Samba!

---
**Firma del Instructor:**  
*ING. Juan Carlos Arreola López*  
Docente de Infraestructura y Servidores Linux - UNISITE
