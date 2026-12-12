# Laboratorio: Instalación y Configuración del Servicio Web (Apache HTTP Server)
**Institución:** UNISITE - Universidad Especializada en Tecnología  
**Carrera:** Ingeniería en Sistemas Computacionales  
**Docente:** ING. Juan Carlos Arreola López  
**Servidor Destino:** Arch Linux Server  

---

## 1. Fundamentos Teóricos del Servicio Web

El servicio Web en entornos GNU/Linux representa la columna vertebral de la entrega de aplicaciones e información corporativa. En Arch Linux, el servidor web por excelencia del proyecto Apache se empaqueta bajo el nombre `apache` (equivalente al demonio `httpd`).

### Competencias a Desarrollar:
* Implementación y compilación modular del servidor Apache HTTP Server.
* Gestión de DocumentRoot en la jerarquía FHS (`/srv/http`).
* Creación de Servidores Virtuales basados en nombres (*Name-based Virtual Hosts*).
* Cifrado de capa de transporte mediante TLS/SSL con módulo `mod_ssl`.
* Ajuste de permisos POSIX y reglas de filtrado de paquetes (Firewall).

---

## 2. Diagrama de Flujo del Servicio Web

```
[ Cliente Web / Navegador ]
            |
            | Petición HTTP (TCP 80) o HTTPS (TCP 443)
            v
[ Firewall UFW / nftables ]
            |
            v
[ Demonio httpd (Apache Server) ]
            |
            +---> Virtual Host: srv-unisite.local
            |           |
            |           +---> DocumentRoot: /srv/http/unisite/public_html
            |
            +---> Módulo SSL (mod_ssl)
                        |
                        +---> Certificado TLS: /etc/httpd/conf/server.crt
                        +---> Llave Privada:  /etc/httpd/conf/server.key
```

---

## 3. Guía Paso a Paso de Configuración

### Paso 1: Instalación de Paquetes
Actualice la base de datos de repositorios e instale el servidor Apache y las herramientas criptográficas OpenSSL:

```bash
sudo pacman -Syu --noconfirm
sudo pacman -S --noconfirm apache openssl
```

### Paso 2: Análisis de la Estructura de Configuración en Arch Linux
A diferencia de Debian/Ubuntu (`/etc/apache2/`), en Arch Linux la configuración reside en:
* `/etc/httpd/conf/httpd.conf` (Archivo maestro de configuración).
* `/etc/httpd/conf/extra/` (Módulos adicionales, Virtual Hosts, SSL).
* `/srv/http/` (Raíz de documentos por defecto).

---

### Paso 3: Configuración del Archivo Maestro (`httpd.conf`)
Abra el archivo `/etc/httpd/conf/httpd.conf` con privilegios administrativos:

```bash
sudo nano /etc/httpd/conf/httpd.conf
```

1. **Definir el ServerName:**  
   Localice la directiva `#ServerName www.example.com:80` y modifíquela:
   ```apache
   ServerName srv-unisite.localdomain:80
   ```

2. **Habilitar Módulos Esenciales:**  
   Asegúrese de que los siguientes módulos no se encuentren comentados:
   ```apache
   LoadModule mpm_event_module modules/mod_mpm_event.so
   LoadModule authz_core_module modules/mod_authz_core.so
   LoadModule dir_module modules/mod_dir.so
   LoadModule mime_module modules/mod_mime.so
   LoadModule log_config_module modules/mod_log_config.so
   LoadModule rewrite_module modules/mod_rewrite.so
   LoadModule ssl_module modules/mod_ssl.so
   LoadModule socache_shmcb_module modules/mod_socache_shmcb.so
   ```

3. **Habilitar Inclusión de Virtual Hosts y SSL:**  
   Al final del archivo, asegúrese de tener activas o agregar las siguientes líneas:
   ```apache
   Include conf/extra/httpd-vhosts.conf
   Include conf/extra/httpd-ssl.conf
   ```

---

### Paso 4: Creación de la Estructura del Sitio Web de UNISITE

Cree el directorio de trabajo para el portal de UNISITE y asigne los permisos correctos:

```bash
sudo mkdir -p /srv/http/unisite/public_html
sudo mkdir -p /srv/http/unisite/logs
```

Cree una página institucional de prueba:

```bash
sudo nano /srv/http/unisite/public_html/index.html
```

Agregue el siguiente contenido con la paleta de **Ingeniería en Sistemas UNISITE**:

```html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>UNISITE - Portal Servidor Web</title>
    <style>
        :root {
            --ac-blue: #03A9F4;
            --ac-dark: #0277BD;
            --bg-paper: #0F1217;
            --card-bg: #171B22;
            --text-ink: #EEF3FA;
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: var(--bg-paper);
            color: var(--text-ink);
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 80vh;
        }
        .container {
            background: var(--card-bg);
            border-top: 5px solid var(--ac-blue);
            padding: 40px;
            border-radius: 12px;
            max-width: 650px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.5);
        }
        h1 { color: var(--ac-blue); margin-bottom: 5px; }
        h3 { color: #81D4FA; margin-top: 0; }
        .status-badge {
            display: inline-block;
            background: rgba(3,169,244,0.15);
            color: var(--ac-blue);
            padding: 6px 14px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
            margin: 15px 0;
            border: 1px solid var(--ac-blue);
        }
        .footer {
            margin-top: 30px;
            border-top: 1px solid #2A313C;
            padding-top: 15px;
            font-size: 0.85em;
            color: #A8B3C4;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>UNISITE</h1>
        <h3>Taller de Infraestructura de Servicios en Red</h3>
        <div class="status-badge">SERVICIO HTTP / HTTPS OPERATIVO</div>
        <p>Servidor Web Apache 2.4 desplegado con éxito sobre la distribución <strong>Arch Linux Server</strong>.</p>
        <p><strong>Configuración:</strong> Virtual Hosts Basados en Nombre y Certificado TLS Cifrado.</p>
        <div class="footer">
            Docente Titular: ING. Juan Carlos Arreola López<br>
            Facultad de Ingeniería en Sistemas Computacionales &copy; 2026
        </div>
    </div>
</body>
</html>
```

Ajuste los permisos POSIX para el usuario del servidor web (`http`):

```bash
sudo chown -R http:http /srv/http/unisite
sudo chmod -R 755 /srv/http/unisite
```

---

### Paso 5: Generación del Certificado Criptográfico TLS/SSL Auto-firmado

Para garantizar la integridad y confidencialidad en el canal de transporte:

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/httpd/conf/server.key \
  -out /etc/httpd/conf/server.crt \
  -subj "/C=MX/ST=Jalisco/L=Guadalajara/O=UNISITE/OU=Ingenieria en Sistemas/CN=srv-unisite.local"
```

Asegure los permisos de la llave privada:
```bash
sudo chmod 600 /etc/httpd/conf/server.key
```

---

### Paso 6: Configuración del Virtual Host (`httpd-vhosts.conf`)

Edite `/etc/httpd/conf/extra/httpd-vhosts.conf`:

```bash
sudo nano /etc/httpd/conf/extra/httpd-vhosts.conf
```

Reemplace su contenido por la siguiente definición profesional:

```apache
# Virtual Host HTTP (Puerto 80)
<VirtualHost *:80>
    ServerAdmin soporte@unisite.com.mx
    DocumentRoot "/srv/http/unisite/public_html"
    ServerName srv-unisite.local
    ServerAlias www.srv-unisite.local
    
    ErrorLog "/srv/http/unisite/logs/unisite-error_log"
    CustomLog "/srv/http/unisite/logs/unisite-access_log" combined

    <Directory "/srv/http/unisite/public_html">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>

# Virtual Host HTTPS Cifrado (Puerto 443)
<VirtualHost *:443>
    ServerAdmin soporte@unisite.com.mx
    DocumentRoot "/srv/http/unisite/public_html"
    ServerName srv-unisite.local
    ServerAlias www.srv-unisite.local

    SSLEngine on
    SSLCertificateFile "/etc/httpd/conf/server.crt"
    SSLCertificateKeyFile "/etc/httpd/conf/server.key"

    ErrorLog "/srv/http/unisite/logs/unisite-ssl-error_log"
    CustomLog "/srv/http/unisite/logs/unisite-ssl-access_log" combined

    <Directory "/srv/http/unisite/public_html">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

---

### Paso 7: Comprobación de Sintaxis y Arranque del Servicio

1. **Test de Sintaxis Apache:**
   ```bash
   sudo apachectl configtest
   ```
   *Debe responder `Syntax OK`.*

2. **Habilitación e inicio con `systemd`:**
   ```bash
   sudo systemctl enable httpd
   sudo systemctl restart httpd
   sudo systemctl status httpd
   ```

---

### Paso 8: Apertura de Puertos en el Firewall (`ufw`)

Instale y habilite las reglas de red para los puertos 80 (HTTP) y 443 (HTTPS):

```bash
sudo pacman -S --noconfirm ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp comment 'SSH Remoto'
sudo ufw allow 80/tcp comment 'Apache HTTP'
sudo ufw allow 443/tcp comment 'Apache HTTPS'
sudo ufw enable
sudo ufw status verbose
```

---

## 4. Pruebas y Validación Docente

1. **Comprobar sockets a la escucha:**
   ```bash
   ss -tulnp | grep -E ':(80|443)'
   ```

2. **Petición local vía terminal:**
   ```bash
   curl -I http://localhost
   curl -kI https://localhost
   ```

3. **Prueba desde equipo cliente:**
   Añada a su archivo de hosts (`/etc/hosts` en Linux o `C:\Windows\System32\drivers\etc\hosts` en Windows):
   ```text
   <IP_DEL_SERVIDOR> srv-unisite.local
   ```
   Abra el navegador en `http://srv-unisite.local` o `https://srv-unisite.local`.

---
**Firma del Instructor:**  
*ING. Juan Carlos Arreola López*  
Docente de Infraestructura y Servidores Linux - UNISITE
