# Laboratorio: Instalación y Configuración del Servicio SAMBA (SMB/CIFS)
**Institución:** UNISITE - Universidad Especializada en Tecnología  
**Carrera:** Ingeniería en Sistemas Computacionales  
**Docente:** ING. Juan Carlos Arreola López  
**Servidor Destino:** Arch Linux Server  

---

## 1. Fundamentos Teóricos del Servicio SAMBA

**Samba** es la suite de interoperabilidad de código abierto estándar para el protocolo **SMB/CIFS** (*Server Message Block / Common Internet File System*). Permite que servidores GNU/Linux actúen como controladores de dominio, servidores de archivos e impresoras integrándose transparentemente con clientes Microsoft Windows, macOS y Linux.

### Componentes y Demonios Esenciales:
* **`smbd`:** Gestiona el intercambio de archivos, permisos, autenticación a nivel de usuario y bloqueos de ficheros.
* **`nmbd`:** Proporciona resolución de nombres NetBIOS e integración con la lista de exploración de red (*Network Neighborhood*).
* **Base de datos TDB (`/var/lib/samba/private/passdb.tdb`):** Almacena las contraseñas cifradas independientes de Samba.

---

## 2. Diagrama de Interoperabilidad Multiplataforma

```
[ Clientes Windows / Linux / macOS ]
                  |
                  | Petición SMBv2 / SMBv3 (Puertos TCP 445 y 139)
                  v
       [ Firewall UFW / nftables ]
                  |
                  v
       [ Demonio smbd & nmbd ]
                  |
                  +---> Recurso Público (Lectura): [Publico_Unisite]
                  |          |
                  |          +---> /srv/samba/publico (Acceso Guest)
                  |
                  +---> Recurso Privado (Lectura/Escritura): [Sistemas_Privado]
                             |
                             +---> /srv/samba/sistemas (Grupo: smbusers)
```

---

## 3. Guía Paso a Paso de Configuración

### Paso 1: Instalación de Paquetes
En Arch Linux, instale el paquete oficial `samba`:

```bash
sudo pacman -S --noconfirm samba smbclient
```

---

### Paso 2: Creación de Grupos, Usuarios y Permisos en el Sistema de Archivos

Samba requiere que los usuarios existan en el sistema Linux antes de registrarse en la base de datos de contraseñas de Samba:

1. **Crear grupo para usuarios autorizados de Samba:**
   ```bash
   sudo groupadd smbusers
   ```

2. **Crear usuario del sistema sin privilegios de shell:**
   ```bash
   sudo useradd -M -s /sbin/nologin -g smbusers smbuser1
   ```

3. **Registrar y fijar contraseña en la base de datos de Samba:**
   ```bash
   sudo smbpasswd -a smbuser1
   sudo smbpasswd -e smbuser1
   ```
   *(La bandera `-e` asegura que la cuenta quede habilitada).*

4. **Creación de directorios para los recursos compartidos:**
   ```bash
   # Directorio Público (Para toda la comunidad)
   sudo mkdir -p /srv/samba/publico
   sudo chmod -R 0777 /srv/samba/publico
   
   # Directorio Privado (Exclusivo Ingeniería en Sistemas)
   sudo mkdir -p /srv/samba/sistemas
   sudo chown -R root:smbusers /srv/samba/sistemas
   sudo chmod -R 0770 /srv/samba/sistemas
   ```

---

### Paso 3: Configuración Maestra de Samba (`/etc/samba/smb.conf`)

Cree o reemplace el archivo de configuración maestro `/etc/samba/smb.conf`:

```bash
sudo nano /etc/samba/smb.conf
```

Introduzca la siguiente configuración estructurada para entornos académicos y corporativos:

```ini
# ========================================================
# SAMBA SERVER CONFIGURATION - UNISITE ARCH LINUX
# Docente: ING. Juan Carlos Arreola López
# ========================================================

[global]
   workgroup = WORKGROUP
   server string = Servidor Samba Arch Linux - UNISITE
   server role = standalone server
   security = user
   map to guest = Bad User
   dns proxy = no
   log file = /var/log/samba/%m.log
   max log size = 50
   
   # Optimización y Seguridad de Protocolos Modernos (SMB2 / SMB3)
   server min protocol = SMB2
   client min protocol = SMB2

# ========================================================
# RECURSO COMPARTIDO 1: PÚBLICO (ACCESO GENERAL SIN LOGIN)
# ========================================================
[Publico_Unisite]
   comment = Carpeta Publica de Documentacion UNISITE
   path = /srv/samba/publico
   public = yes
   guest ok = yes
   read only = yes
   browseable = yes

# ========================================================
# RECURSO COMPARTIDO 2: PRIVADO (DEPARTAMENTO DE SISTEMAS)
# ========================================================
[Sistemas_Privado]
   comment = Area Restringida de Ingenieria en Sistemas
   path = /srv/samba/sistemas
   valid users = @smbusers
   read only = no
   writable = yes
   browseable = yes
   create mask = 0660
   directory mask = 0770
   force group = smbusers
```

---

### Paso 4: Comprobación de Sintaxis con `testparm`

Herramienta nativa para auditar posibles errores léxicos o advertencias en `smb.conf`:

```bash
testparm
```
*Presione Enter y verifique que responda: `Loaded services file OK`.*

---

### Paso 5: Apertura de Puertos en el Firewall (`ufw`)

Samba utiliza los puertos NetBIOS (UDP 137, 138; TCP 139) y el puerto directo de Active Directory / SMB sobre TCP (445):

```bash
sudo ufw allow 137,138/udp comment 'Samba NetBIOS Name/Datagram'
sudo ufw allow 139,445/tcp comment 'Samba SMB Session'
sudo ufw reload
sudo ufw status verbose
```

---

### Paso 6: Arranque y Habilitación de Demonios `systemd`

En Arch Linux se gestionan los servicios `smb.service` y opcionalmente `nmb.service`:

```bash
sudo systemctl enable smb.service nmb.service
sudo systemctl restart smb.service nmb.service
sudo systemctl status smb.service
```

Verifique sockets en escucha:
```bash
ss -tulnp | grep -E ':(139|445)'
```

---

## 4. Pruebas y Validación Multiplataforma

### Prueba 1: Auditoría Local con `smbclient`
Liste los recursos compartidos disponibles en el servidor:

```bash
smbclient -L localhost -U%
```

Conéctese al recurso privado con el usuario creado:
```bash
smbclient //localhost/Sistemas_Privado -U smbuser1
```
Dentro de la consola SMB:
```text
smb: \> mkdir documentos_docente
smb: \> ls
smb: \> exit
```

### Prueba 2: Conexión desde Clientes Microsoft Windows
1. Presione `Win + R` en la estación de trabajo de laboratorio.
2. Ingrese: `\\<IP_DEL_SERVIDOR>\` (ejemplo: `\\192.168.1.150`).
3. Acceda a `Publico_Unisite` (acceso directo sin credenciales).
4. Acceda a `Sistemas_Privado`: ingrese usuario `smbuser1` y la contraseña asignada. Cree y edite archivos para validar la cuota de escritura.

### Prueba 3: Montaje Persistente en Clientes Linux (`/etc/fstab`)
```bash
sudo mkdir -p /mnt/sistemas_unisite
sudo mount -t cifs //srv-unisite.local/Sistemas_Privado /mnt/sistemas_unisite -o username=smbuser1,gid=1000,uid=1000
```

---
**Firma del Instructor:**  
*ING. Juan Carlos Arreola López*  
Docente de Infraestructura y Servidores Linux - UNISITE
