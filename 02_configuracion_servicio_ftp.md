# Laboratorio: Instalación y Configuración del Servicio FTP Seguro (vsftpd)
**Institución:** UNISITE - Universidad Especializada en Tecnología  
**Carrera:** Ingeniería en Sistemas Computacionales  
**Docente:** ING. Juan Carlos Arreola López  
**Servidor Destino:** Arch Linux Server  

---

## 1. Fundamentos Teóricos del Servicio FTP

El protocolo de transferencia de archivos (**FTP - File Transfer Protocol**) opera sobre el modelo cliente-servidor empleando dos canales de comunicación independientes:
1. **Canal de Control (Puerto TCP 21):** Transmisión de comandos, autenticación y códigos de estado.
2. **Canal de Datos (Puertos pasivos dinámicos TCP 40000-40100):** Transferencia de bytes efectiva de archivos y listados de directorio.

En este taller utilizaremos **vsftpd** (*Very Secure FTP Daemon*), el servidor FTP más rápido, estable y seguro en la industria Linux, implementando confinamiento estricto mediante **Jaula Chroot** para prevenir escalamiento de privilegios o navegación fuera del directorio asignado.

---

## 2. Diagrama de Arquitectura de vsftpd

```
[ Cliente FTP (FileZilla / Terminal) ]
           |
           |---> [TCP 21] Canal de Comandos (Autenticación vsftpd)
           |
           |---> [TCP 40000 - 40100] Modo Pasivo (Transferencia de Datos)
           |
           v
[ Demonio vsftpd (Arch Linux) ]
           |
           +---> Usuario: ftpuser1 (Shell: /sbin/nologin)
           |         |
           |         +---> Jaula Chroot: /srv/ftp/ftpuser1/
           |                   |
           |                   +---> Directorio de Subida: upload/
           |
           +---> Filtro de Acceso: /etc/vsftpd.userlist
```

---

## 3. Guía Paso a Paso de Configuración

### Paso 1: Instalación de Paquetes
Instale el demonio `vsftpd` e inetutils si requiere clientes locales:

```bash
sudo pacman -S --noconfirm vsftpd inetutils
```

### Paso 2: Creación de la Estructura de Directorios y Cuentas de Usuario

Por principios de seguridad de sistemas, los usuarios de transferencia de archivos **no deben tener acceso a shell interactivo** (Bash/Zsh):

1. **Crear usuario FTP dedicado sin acceso a consola:**
   ```bash
   sudo useradd -m -c "Usuario FTP UNISITE" -s /sbin/nologin ftpuser1
   sudo passwd ftpuser1
   ```

2. **Garantizar que `/sbin/nologin` sea una shell válida para PAM:**
   Verifique que `/sbin/nologin` o `/usr/bin/nologin` esté listado en `/etc/shells`:
   ```bash
   grep -E 'nologin' /etc/shells || echo "/sbin/nologin" | sudo tee -a /etc/shells
   ```

3. **Configuración de la Jaula Chroot:**
   Por requerimiento de seguridad de vsftpd, el directorio raíz del chroot **no debe tener permisos de escritura** para el usuario. Por ello se crea un subdirectorio `upload`:
   ```bash
   sudo mkdir -p /srv/ftp/ftpuser1/upload
   sudo chown root:root /srv/ftp/ftpuser1
   sudo chmod 755 /srv/ftp/ftpuser1
   
   # Asignar permisos de escritura únicamente a la carpeta de subida
   sudo chown ftpuser1:ftpuser1 /srv/ftp/ftpuser1/upload
   sudo chmod 775 /srv/ftp/ftpuser1/upload
   ```

---

### Paso 3: Configuración Maestra de vsftpd (`/etc/vsftpd.conf`)

Haga un respaldo de la configuración por defecto:
```bash
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.backup
```

Edite `/etc/vsftpd.conf`:
```bash
sudo nano /etc/vsftpd.conf
```

Aplique la siguiente configuración corporativa:

```ini
# ========================================================
# ARCH LINUX - VSFTPD CONFIGURATION (UNISITE LAB)
# Docente: ING. Juan Carlos Arreola López
# ========================================================

# Modo demonio independiente
listen=YES
listen_ipv6=NO

# Deshabilitar acceso anónimo por seguridad
anonymous_enable=NO

# Permitir inicio de sesión a usuarios locales del sistema
local_enable=YES

# Habilitar comandos de escritura y modificación de archivos
write_enable=YES

# Máscara de permisos de creación de archivos (644 para ficheros, 755 directorios)
local_umask=022

# Mensaje de bienvenida institucional
ftpd_banner=Bienvenido al Servidor FTP Seguro de UNISITE (Arch Linux).

# ========================================================
# JAULA CHROOT (CONFINAMIENTO DE DIRECTORIO)
# ========================================================
chroot_local_user=YES
allow_writeable_chroot=YES
user_sub_token=$USER
local_root=/srv/ftp/$USER

# ========================================================
# PUERTOS PARA MODO PASIVO (DETRÁS DE FIREWALL / NAT)
# ========================================================
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100

# ========================================================
# CONTROL DE ACCESO MEDIANTE LISTA BLANCA DE USUARIOS
# ========================================================
userlist_enable=YES
userlist_file=/etc/vsftpd.userlist
userlist_deny=NO

# ========================================================
# REGISTRO Y AUDITORÍA
# ========================================================
xferlog_enable=YES
xferlog_file=/var/log/vsftpd.log
xferlog_std_format=YES
```

---

### Paso 4: Creación de la Lista Blanca de Usuarios Autorizados

Agregue el usuario creado a `/etc/vsftpd.userlist`:

```bash
echo "ftpuser1" | sudo tee -a /etc/vsftpd.userlist
```

---

### Paso 5: Apertura de Puertos en el Firewall (`ufw`)

Habilite el puerto de control 21 y el rango pasivo definido (40000 al 40100):

```bash
sudo ufw allow 20:21/tcp comment 'FTP Control y Datos Activo'
sudo ufw allow 40000:40100/tcp comment 'FTP Rango Pasivo'
sudo ufw reload
sudo ufw status verbose
```

---

### Paso 6: Arranque y Verificación del Demonio

Habilite e inicie el servicio con `systemd`:

```bash
sudo systemctl enable vsftpd
sudo systemctl restart vsftpd
sudo systemctl status vsftpd
```

Verifique que el puerto 21 esté en estado `LISTEN`:
```bash
ss -tulnp | grep :21
```

---

## 4. Pruebas de Funcionamiento y Validación Docente

### Prueba 1: Conexión mediante Cliente Terminal CLI
Desde otra terminal o máquina cliente:

```bash
ftp srv-unisite.local
# Ingrese usuario: ftpuser1
# Ingrese contraseña configurada
```

Dentro de la sesión FTP interactiva:
```text
ftp> pwd
257 "/" is current directory.
ftp> cd upload
250 Directory successfully changed.
ftp> put prueba_documento.txt
226 Transfer complete.
ftp> ls
-rw-r--r--    1 1001     1001           24 Dec 08 19:10 prueba_documento.txt
ftp> bye
```

### Prueba 2: Validación de la Jaula Chroot
Intente ejecutar `cd /etc` o `cd ..` desde la raíz. El servidor debe impedir la salida, manteniendo al usuario confinado en su entorno aislado.

### Prueba 3: Auditoría en Tiempo Real
Revise el archivo de auditoría para verificar la trazabilidad de operaciones:

```bash
sudo tail -f /var/log/vsftpd.log
```

---
**Firma del Instructor:**  
*ING. Juan Carlos Arreola López*  
Docente de Infraestructura y Servidores Linux - UNISITE
