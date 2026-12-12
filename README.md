# TALLER ADMINISTRACION LINUX
### Web (Apache), FTP Seguro (vsftpd) y Samba (SMB/CIFS) sobre Servidor Arch Linux

![UNISITE Logo](assets/img/logo_full_dark.png)

* **Institución:** [Universidad UNISITE](https://www.unisite.com.mx/) (Guadalajara, Jalisco, México)
* **Carrera:** Ingeniería en Sistemas Computacionales
* **Identidad Visual:** Azul Oficial de Ingeniería en Sistemas (`#03A9F4` / `#0277BD`)
* **Docente Especialista:** **ING. Juan Carlos Arreola López**

---

## 📌 Descripción del Taller

Este repositorio contiene todo el material didáctico, técnico y operativo para impartir y ejecutar el laboratorio práctico de **Administración de Servidores e Infraestructura de Servicios en GNU/Linux**. 

Los estudiantes desplegarán desde cero un servidor base con **Arch Linux** bajo arquitectura UEFI y GPT, para posteriormente implementar, aislar y securizar tres de los servicios troncales en redes corporativas:
1. **Servicio Web Corporativo:** Servidor HTTP Apache 2.4 con Servidores Virtuales (*Virtual Hosts*), soporte TLS/SSL y gestión de logs.
2. **Servicio de Transferencia Segura (FTP):** Servidor `vsftpd` con confinamiento en **Jaula Chroot**, cuentas de usuario sin shell interactivo (`/sbin/nologin`) y parametrización de puertos para modo pasivo.
3. **Servicio de Interoperabilidad Multiplataforma (Samba):** Servidor SMB/CIFS con recursos compartidos públicos y privados, autenticación por base de datos TDB y control estricto de permisos POSIX.

---

## 📂 Estructura de Archivos del Laboratorio

| Archivo | Tipo | Descripción |
| :--- | :--- | :--- |
| [**`presentacion.html`**](file:///home/carlosarreola/sources/prueba/presentacion.html) | HTML5 Interactivo | **Presentación interactiva de 15 diapositivas** con el branding oficial de UNISITE, navegación por teclado, pantalla completa y animaciones. |
| [**`presentacion_laboratorio_servicios.md`**](file:///home/carlosarreola/sources/prueba/presentacion_laboratorio_servicios.md) | Markdown / Marp | Versión editable de la presentación de 15 diapositivas, compatible con Marp CLI, Obsidian o visores Markdown. |
| [**`00_instalacion_servidor_arch_linux.md`**](file:///home/carlosarreola/sources/prueba/00_instalacion_servidor_arch_linux.md) | Manual Técnico | Guía paso a paso de la instalación de Arch Linux Server desde cero (UEFI, GPT, pacstrap, fstab, chroot, GRUB, usuarios sudo y SSH). |
| [**`01_configuracion_servicio_web.md`**](file:///home/carlosarreola/sources/prueba/01_configuracion_servicio_web.md) | Manual Técnico | Guía paso a paso de instalación y configuración de Apache HTTP Server, Virtual Hosts basados en nombre, certificados SSL/TLS y firewall UFW. |
| [**`02_configuracion_servicio_ftp.md`**](file:///home/carlosarreola/sources/prueba/02_configuracion_servicio_ftp.md) | Manual Técnico | Guía paso a paso de instalación y securización de vsftpd con jaula chroot, puertos de modo pasivo y lista blanca de usuarios. |
| [**`03_configuracion_servicio_samba.md`**](file:///home/carlosarreola/sources/prueba/03_configuracion_servicio_samba.md) | Manual Técnico | Guía paso a paso de implementación de Samba SMB/CIFS, recursos compartidos públicos/privados, usuarios `smbpasswd` y permisos POSIX. |
| [**`lab-qemu/`**](file:///home/carlosarreola/sources/prueba/lab-qemu/) | Entorno Virtual QEMU | **Laboratorio portable QEMU/KVM** para levantar simultáneamente el servidor Arch Linux y el cliente Windows 10 con red privada virtual y menú interactivo (`./menu.sh`). |
| **`assets/img/`** | Recursos Visuales | Logotipos oficiales de UNISITE (versiones dark y light de alta resolución). |

---

## 🖥️ Cómo Visualizar la Presentación de Diapositivas

### Opción 1: En cualquier Navegador Web (Recomendado para Clase)
Abra el archivo [`presentacion.html`](file:///home/carlosarreola/sources/prueba/presentacion.html) con su navegador preferido (Firefox, Chrome, Edge).

* **Controles de navegación:**
  * `Flecha Derecha` / `Barra Espaciadora` / `Page Down`: Avanzar a la siguiente diapositiva.
  * `Flecha Izquierda` / `Page Up`: Retroceder a la diapositiva anterior.
  * `Inicio (Home)` / `Fin (End)`: Ir a la primera o última diapositiva.
  * Tecla `F`: Activar o salir del modo **Pantalla Completa**.

### Opción 2: Generar PDF o Diapositivas con Marp
Si dispone de Node.js o la extensión de Marp en VS Code:
```bash
npx @marp-team/marp-cli presentacion_laboratorio_servicios.md --pdf
```

---

## 🛡️ Matriz de Puertos y Firewall del Laboratorio

```
                      [ Red de Clientes LAN ]
                                 │
                   (UFW Default Deny Incoming)
                                 │
        ┌────────────┬───────────┼───────────┬────────────┐
        │            │           │           │            │
      TCP 22      TCP 80      TCP 443     TCP 21     TCP 139/445
      (SSH)       (HTTP)      (HTTPS)     (FTP)        (SAMBA)
                                             │
                                     TCP 40000-40100
                                       (FTP Pasivo)
```

---

## 👨‍🏫 Firma y Acreditación Docente

**ING. Juan Carlos Arreola López**  
*Docente de Infraestructura y Administración de Servidores Linux*  
*Facultad de Ingeniería en Sistemas Computacionales*  
*Universidad UNISITE — Guadalajara, Jalisco, México*
