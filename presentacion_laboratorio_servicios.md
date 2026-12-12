---
marp: true
theme: default
paginate: true
header: 'UNISITE | Ingeniería en Sistemas Computacionales'
footer: 'ING. Juan Carlos Arreola López - Taller de Servicios Linux'
style: |
  :root {
    --ac: #03A9F4;
    --ac-dark: #0277BD;
    --ac-lt: #81D4FA;
    --bg-dark: #0F1217;
    --card-bg: #171B22;
    --text-main: #EEF3FA;
    --text-muted: #A8B3C4;
    --border-color: #2A313C;
  }
  section {
    background-color: var(--bg-dark);
    color: var(--text-main);
    font-family: 'Roboto', 'Segoe UI', system-ui, sans-serif;
    padding: 40px 60px;
  }
  h1 {
    color: var(--ac);
    font-weight: 800;
  }
  h2 {
    color: var(--ac-lt);
    border-bottom: 2px solid var(--ac-dark);
    padding-bottom: 8px;
  }
  h3 {
    color: var(--ac);
  }
  code {
    background-color: #05070a;
    color: #4FC3F7;
    border: 1px solid var(--border-color);
    border-radius: 4px;
    padding: 2px 6px;
  }
  pre code {
    padding: 12px;
    display: block;
  }
  blockquote {
    border-left: 4px solid var(--ac);
    background: rgba(3, 169, 244, 0.08);
    padding: 10px 20px;
    color: #EEF3FA;
  }
---

<!-- Slide 1 -->
# TALLER ADMINISTRACION LINUX
### Web (Apache), FTP Seguro (vsftpd) y Samba (SMB/CIFS) sobre Arch Linux Server

![UNISITE Logo](assets/img/logo_full_dark.png)

**Institución:** Universidad UNISITE (Guadalajara, Jalisco)  
**Facultad:** Ingeniería en Sistemas Computacionales  
**Identidad Gráfica:** Azul Institucional Sistemas (`#03A9F4` / `#0277BD`)  
**Docente Titular:** **ING. Juan Carlos Arreola López**  

---

<!-- Slide 2 -->
## Diapositiva 2: Objetivos de Aprendizaje y Competencias

### Competencia General
El estudiante implementará, configurará y auditará servicios de red corporativos sobre un entorno de producción **Arch Linux Server**, garantizando alta disponibilidad, aislamiento por permisos POSIX y cifrado en el canal de comunicación.

### Competencias Específicas
* **Despliegue Base:** Dominio de particionado GPT, arranque UEFI y gestión de paquetes con `pacman`.
* **Servicio Web:** Configuración de Virtual Hosts, módulos Apache y certificados TLS/SSL.
* **Servicio FTP:** Confinamiento estricto de usuarios en **Jaula Chroot** y parametrización de puertos pasivos.
* **Servicio Samba:** Interoperabilidad multiplataforma (Windows/Linux) y autenticación segura con `smbpasswd`.
* **Seguridad Perimetral:** Filtrado de paquetes con UFW/nftables e inspección de sockets con `ss`.

---

<!-- Slide 3 -->
## Diapositiva 3: Arquitectura y Topología del Laboratorio

```
                      [ Red de Clientes de Laboratorio ]
                      (Windows 10/11 - Linux Workstation)
                                     |
                                     | LAN (192.168.1.0/24)
                                     v
                 +----------------------------------------+
                 |    FIREWALL PERIMETRAL (UFW / nft)     |
                 |  Puertos: 21, 22, 80, 443, 139, 445    |
                 +----------------------------------------+
                                     |
                 +----------------------------------------+
                 |     SERVIDOR DOCENTE: srv-unisite      |
                 |        ARCH LINUX SERVER (Kernel 6.x)  |
                 +-------------------+--------------------+
                                     |
        +----------------------------+----------------------------+
        |                            |                            |
  [ HTTPD (Apache) ]         [ VSFTPD Server ]            [ SAMBA Server ]
  TCP 80 / TCP 443           TCP 21 + Pasivos             TCP 139 / TCP 445
  VHosts & SSL               Chroot Jail (/srv/ftp)       Recursos Compartidos
```

---

<!-- Slide 4 -->
## Diapositiva 4: Fase 1 - Despliegue Base de Arch Linux Server

### ¿Por qué Arch Linux para formar Administradores de Sistemas?
* **Filosofía KISS (*Keep It Simple, Stupid*):** Transparencia total sin scripts de configuración opacos.
* **Control Absoluto:** Cada servicio, módulo y regla es instalada y auditada manualmente por el ingeniero.
* **Gestión Moderna:** Uso del estándar `systemd` para gestión de demonios, sockets y temporizadores.

### Hitos Cruciales de la Instalación Base:
1. Verificación del entorno EFI (`/sys/firmware/efi/efivars`).
2. Particionado GPT con partición EFI FAT32 (`/boot`) y partición raíz `ext4`.
3. Inyección del sistema con `pacstrap /mnt base linux linux-firmware base-devel`.
4. Enjaulamiento `arch-chroot /mnt` y despliegue del gestor de arranque `grub-efi`.

---

<!-- Slide 5 -->
## Diapositiva 5: Endurecimiento Inicial y Gestión de Red

### 1. Parámetros de Red y Resolución DNS
```bash
hostnamectl set-hostname srv-unisite
systemctl enable --now NetworkManager
```

### 2. Principio de Menor Privilegio (Sudoers)
* La administración cotidiana nunca se realiza directamente como superusuario `root`.
* Creación de usuario administrativo miembro del grupo `wheel`:
```bash
useradd -m -g users -G wheel -s /bin/bash adminlab
passwd adminlab
# Autorización en /etc/sudoers -> %wheel ALL=(ALL:ALL) ALL
```

### 3. Servicio de Acceso Remoto Seguro (OpenSSH)
* Demonio `sshd` habilitado con llaves criptográficas para administración remota de consola.

---

<!-- Slide 6 -->
## Diapositiva 6: Fase 2 - Fundamentos del Servicio Web (Apache HTTP)

### Arquitectura Modular de Apache 2.4 en Arch Linux
* **Binario:** `/usr/bin/httpd` (Servicio `httpd.service`).
* **Directorio de Configuración:** `/etc/httpd/conf/` y `/etc/httpd/conf/extra/`.
* **Directorio Raíz Corporativo:** `/srv/http/unisite/public_html`.
* **Modelo MPM (*Multi-Processing Module*):** MPM Event para alto rendimiento concurrente.

### Módulos Esenciales a Activar en `httpd.conf`:
* `mod_authz_core.so`: Control de acceso y directivas `Require`.
* `mod_ssl.so`: Cifrado criptográfico de sesión.
* `mod_rewrite.so`: Reescrutura de URL para aplicaciones empresariales.
* `mod_socache_shmcb.so`: Caché de sesiones SSL en memoria compartida.

---

<!-- Slide 7 -->
## Diapositiva 7: Configuración de Virtual Hosts Basados en Nombre

Los Servidores Virtuales permiten hospedar múltiples dominios en una misma dirección IP:

```apache
# /etc/httpd/conf/extra/httpd-vhosts.conf
<VirtualHost *:80>
    ServerAdmin soporte@unisite.com.mx
    DocumentRoot "/srv/http/unisite/public_html"
    ServerName srv-unisite.local
    ErrorLog "/srv/http/unisite/logs/unisite-error_log"
    CustomLog "/srv/http/unisite/logs/unisite-access_log" combined

    <Directory "/srv/http/unisite/public_html">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```
*Validación de sintaxis:* `apachectl configtest` $\rightarrow$ `Syntax OK`.

---

<!-- Slide 8 -->
## Diapositiva 8: Seguridad Web: Cifrado TLS/SSL y Permisos POSIX

### Generación de Certificado X.509 Robusto:
```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/httpd/conf/server.key \
  -out /etc/httpd/conf/server.crt \
  -subj "/C=MX/ST=Jalisco/L=Guadalajara/O=UNISITE/CN=srv-unisite.local"
chmod 600 /etc/httpd/conf/server.key
```

### Configuración del Host Seguro (Puerto 443):
* Directivas `SSLEngine on`, `SSLCertificateFile` y `SSLCertificateKeyFile`.

### Alineación de Permisos del Árbol Web:
```bash
chown -R http:http /srv/http/unisite
chmod -R 755 /srv/http/unisite
```

---

<!-- Slide 9 -->
## Diapositiva 9: Fase 3 - Servicio FTP Seguro (vsftpd)

### ¿Por qué vsftpd (*Very Secure FTP Daemon*)?
Diseñado con una arquitectura modular orientada a la seguridad que previene activamente desbordamientos de búfer y ataques por escalamiento de privilegios.

### El Reto de los Dos Canales y Firewalls (Modo Pasivo):
* **Canal de Control:** Puerto TCP 21 (Autenticación y comandos).
* **Canal de Datos:** Puertos TCP aleatorios. Detrás de firewalls se debe delimitar un rango pasivo predecible:

```ini
# Configuración en /etc/vsftpd.conf
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
```
*Garantiza que el firewall permita la transmisión de paquetes sin bloquear los flujos de subida/descarga.*

---

<!-- Slide 10 -->
## Diapositiva 10: Jaula Chroot y Confinamiento de Usuarios FTP

### Medidas de Seguridad Implementadas:
1. **Usuarios sin Shell:** Creación de usuarios con `/sbin/nologin`.
2. **Lista Blanca:** Solo los usuarios explícitos en `/etc/vsftpd.userlist` pueden autenticarse.
3. **Aislamiento en Jaula (*Chroot*):** El usuario no puede salir de su directorio asignado.

```ini
# Directivas en /etc/vsftpd.conf
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
allow_writeable_chroot=YES
local_root=/srv/ftp/$USER
userlist_enable=YES
userlist_deny=NO
```

*Estructura de permisos didáctica:* La raíz `/srv/ftp/$USER` pertenece a `root:root (755)`, y la carpeta `/srv/ftp/$USER/upload` pertenece a `$USER (775)`.

---

<!-- Slide 11 -->
## Diapositiva 11: Fase 4 - Interoperabilidad Multiplataforma con Samba

### El Rol de Samba en la Empresa Moderna
Permite compartir carpetas y recursos de almacenamiento entre Linux, Windows y macOS empleando el protocolo estándar de red **SMB/CIFS** (*Server Message Block*).

### Arquitectura de Demonios en Arch Linux:
* **`smb.service`:** Servicio de compartición de archivos y autenticación.
* **`nmb.service`:** Servicio de nombres NetBIOS e identificación en el vecindario de red.

### Dos Niveles de Autenticación Requeridos:
1. El usuario debe existir como cuenta en el sistema Linux (`useradd`).
2. El usuario debe poseer contraseña cifrada en la base SAMBA (`smbpasswd -a`).

---

<!-- Slide 12 -->
## Diapositiva 12: Configuración de Recursos en `/etc/samba/smb.conf`

```ini
[global]
   workgroup = WORKGROUP
   server string = Servidor Arch Linux - UNISITE
   security = user
   map to guest = Bad User
   server min protocol = SMB2

[Publico_Unisite]
   comment = Documentacion Publica de Estudiantes
   path = /srv/samba/publico
   public = yes
   read only = yes

[Sistemas_Privado]
   comment = Area Exclusiva de Ingenieria en Sistemas
   path = /srv/samba/sistemas
   valid users = @smbusers
   read only = no
   create mask = 0660
   directory mask = 0770
```

---

<!-- Slide 13 -->
## Diapositiva 13: Matriz Integral de Permisos POSIX y Firewall

| Servicio | Puerto de Red | Protocolo | Directorio FHS | Propietario / Grupo | Permisos |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **SSH** | 22 | TCP | `/home/adminlab` | `adminlab:users` | `700` |
| **HTTP Web** | 80 | TCP | `/srv/http/unisite` | `http:http` | `755` |
| **HTTPS Web** | 443 | TCP | `/srv/http/unisite` | `http:http` | `755` |
| **FTP Control**| 21 | TCP | `/srv/ftp/user` | `root:root` | `755` |
| **FTP Pasivo** | 40000-40100 | TCP | `/srv/ftp/user/upload`| `ftpuser:ftpuser`| `775` |
| **Samba SMB** | 139, 445 | TCP | `/srv/samba/sistemas`| `root:smbusers` | `770` |

### Reglas Activas con UFW:
```bash
ufw allow 22,80,443/tcp
ufw allow 20:21/tcp && ufw allow 40000:40100/tcp
ufw allow 137,138/udp && ufw allow 139,445/tcp
```

---

<!-- Slide 14 -->
## Diapositiva 14: Auditoría, Monitoreo y Pruebas de Calidad

### Herramientas de Verificación en Tiempo Real:
1. **Inspección de Sockets:**
   ```bash
   ss -tulnp | grep -E ':(80|443|21|139|445)'
   ```
2. **Validación de Archivos de Registro (Logs de Auditoría):**
   * Web: `tail -f /srv/http/unisite/logs/unisite-access_log`
   * FTP: `tail -f /var/log/vsftpd.log`
   * Samba: `tail -f /var/log/samba/*.log`
3. **Auditoría de Servicios con systemd:**
   ```bash
   systemctl status httpd vsftpd smb
   journalctl -u httpd -n 20 --no-pager
   ```

---

<!-- Slide 15 -->
## Diapositiva 15: ¡Lo Logramos! Lo que nos llevamos de este Taller

¡Muchas felicidades por llegar hasta aquí! Meterse a las entrañas de Linux desde cero no es cualquier cosa, y hoy demostraron que tienen todo para levantar y cuidar servidores como verdaderos profesionales.

### Lo que logramos juntos en la práctica:
* 🌐 **Apache al 100:** Levantaste tu propio sitio web con dominio local y certificado seguro SSL bien puesto, para que la navegación esté siempre protegida.
* 📁 **FTP seguro y enjaulado:** Dejaste vsftpd con los usuarios bien aislados: pueden subir y bajar sus archivos a gusto, pero sin meterse a curiosear donde no deben.
* 🤝 **Samba (amistad con Windows):** Pusiste a convivir dos mundos. Ahora cualquier equipo en la red puede compartir carpetas y trabajar en equipo sin problemas de permisos.
* 🛡️ **Blindaje bajo control:** Le pusiste candado a los puertos con el firewall UFW y afinaste los permisos a mano. ¡Aquí nada entra sin tu visto bueno!

---

### ¡Muchas Gracias por su Atención y Participación!

> **Dedicatoria:**  
> *«Este taller está dedicado es para la recuperación de salud, del amigo Luis Casillas.»*

---

### Universidad UNISITE - Tecnología e Innovación
**Docente Titular del Taller:**  
### **ING. Juan Carlos Arreola López**  
*Facultad de Ingeniería en Sistemas Computacionales*  
*Guadalajara, Jalisco, México*
