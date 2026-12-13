# -Instalación-de-CMS-en-pila-LEMP  

Francisco Javier Díaz Garrón  
13/12/2026  
ASIR 2º  

## Índice  

1. [Introducción e infraestructura](#1-introducción-e-infraestructura)  
2. [Scripts de aprovisionamiento y configuración](#2-scripts-de-aprovisionamiento-y-configuración)  
   - [2.1. Configuración de la máquina virtual (`Vagrantfile` y `.env`)](#21-configuración-de-la-máquina-virtual-vagrantfile-y-env)  
   - [2.2. Script de la pila LEMP (`provision/lemp.sh`)](#22-script-de-la-pila-lemp-provisionlempsh)  
   - [2.3. Script de instalación de WordPress (`provision/wordpress.sh`)](#23-script-de-instalación-de-wordpress-provisionwordpresssh)  
   - [2.4. Script de configuración HTTPS y HTTP/2 (`provision/https.sh`)](#24-script-de-configuración-https-y-http2-provisionhttpssh)  
   - [2.5. Script de refuerzo de seguridad (`provision/security.sh`)](#25-script-de-refuerzo-de-seguridad-provisionsecuritysh)  
3. [Informe de auditoría con WPScan](#3-informe-de-auditoría-con-wpscan)  
4. [Comprobaciones de funcionamiento](#4-comprobaciones-de-funcionamiento)
5. [Problemas encontrados y cómo se resolvieron](#5-problemas-encontrados-y-cómo-se-resolvieron)
6. [Bibliografía](#6-bibliografía)

## 1. Introducción e infraestructura  

En esta práctica se ha desplegado el sistema de gestión de contenidos CMS WordPress sobre una única máquina virtual con una pila LEMP (Linux, Nginx, MariaDB y PHP-FPM), automatizando todo el proceso mediante Vagrant y VirtualBox para que, con un único comando vagrant up, toda la infraestructura quede instalada, configurada y asegurada sin realizar ninguna acción de forma manual.  

Además, el sitio web esta cifrado mediante protocolo HTTPS con un certificado autofirmado válido para localhost, redirección automática desde HTTP, protocolo HTTP/2 activado y diversas medidas de seguridad vistas antes y después con WPScan.  

### Características de la infraestructura  
* **Sistema operativo:** Debian 12 Bookworm (`debian/bookworm64`).  
* **Nombre de la máquina (hostname):** `lempFranciscoJavierDiazGarron`.  
* **Recursos asignados:** 2 CPU y 1536 MB de memoria RAM.  
* **Mapeo de puertos (Port Forwarding):**  
  * Puerto `8080` del anfitrión al puerto `80` de la máquina virtual (`http://localhost:8080`).  
  * Puerto `8443` del anfitrión al puerto `443` de la máquina virtual (`https://localhost:8443`).  
* **Aislamiento de base de datos:** MariaDB escucha únicamente en la interfaz local (`127.0.0.1`), sin acceso desde el exterior.  

### Puesta en marcha desde el repositorio  
Para evitar subir contraseñas reales a GitHub, el repositorio incluye el fichero `.env.example`. Para desplegar la aplicación tras clonar el repositorio basta con ejecutar:  


```bash  
cp .env.example .env  
vagrant up  
```  

## 2. Scripts de aprovisionamiento y configuración  

#### Fichero `Vagrantfile`  
* `Vagrant.configure("2") do |config|` --> Esta línea indica el inicio de la configuración de Vagrant utilizando la versión 2 de su sintaxis.  
* `config.vm.box = "debian/bookworm64"` --> Esta línea indica a Vagrant que debe descargar y utilizar la imagen base oficial de Debian 12 (Bookworm) de 64 bits.  
* `config.vm.define "lemp" do |web|` --> Esta línea define una máquina virtual llamada `lemp` dentro del entorno de Vagrant y abre su bloque de configuración bajo el identificador `web`.  
* `web.vm.hostname = "lempFranciscoJavierDiazGarron"` --> Esta línea asigna el nombre de host (hostname) requerido a la máquina virtual dentro del sistema operativo.  
* `web.vm.network "forwarded_port", guest: 80, host: 8080` --> Esta línea configura la redirección de puertos para que las peticiones al puerto `8080` de nuestro ordenador anfitrión lleguen al puerto `80` (HTTP) de la máquina virtual.  
* `web.vm.network "forwarded_port", guest: 443, host: 8443` --> Esta línea redirige el puerto `8443` del anfitrión al puerto `443` (HTTPS) de la máquina virtual.  
* `web.vm.synced_folder ".", "/vagrant", disabled: false` --> Esta línea habilita la carpeta compartida entre el directorio actual del anfitrión y la ruta `/vagrant` dentro de la máquina virtual para poder leer el fichero `.env`.  
* `web.vm.provider "virtualbox" do |vb|` --> Esta línea abre el bloque de configuración específico para el proveedor VirtualBox.  
* `vb.name = "lempFranciscoJavierDiazGarron"` --> Esta línea asigna el nombre visible que tendrá la máquina virtual dentro de la interfaz de VirtualBox.  
* `vb.memory = "1536"` --> Esta línea asigna 1536 MB (1,5 GB) de memoria RAM a la máquina virtual.  
* `vb.cpus = 2` --> Esta línea asigna 2 núcleos de procesador virtuales a la máquina.  
* `web.vm.provision "shell", path: "provision/lemp.sh"` --> Esta línea indica a Vagrant que debe ejecutar el script de aprovisionamiento `lemp.sh` para instalar la pila LEMP.  
* `web.vm.provision "shell", path: "provision/wordpress.sh"` --> Esta línea ejecuta a continuación el script `wordpress.sh` para instalar y configurar el CMS WordPress.  
* `web.vm.provision "shell", path: "provision/https.sh"` --> Esta línea ejecuta el script `https.sh` para configurar el certificado SSL, HTTPS y HTTP/2 en Nginx.  
* `web.vm.provision "shell", path: "provision/security.sh"` --> Esta línea ejecuta por último el script `security.sh` para aplicar las medidas de refuerzo y bastión de seguridad.  

#### Ficheros `.gitignore` y `.env` / `.env.example`  
* `.env` (en `.gitignore`) --> Esta línea indica a Git que ignore el archivo `.env` para no subir nunca contraseñas reales al repositorio público de GitHub.  
* `.vagrant/` (en `.gitignore`) --> Esta línea excluye la carpeta interna donde Vagrant guarda los discos y metadatos de la máquina virtual.  
* `*.log` (en `.gitignore`) --> Esta línea evita que se suban archivos de registro temporal al repositorio.  
* `DB_NAME`, `DB_USER`, `DB_PASS` (en `.env.example` y `.env`) --> Estas variables definen el nombre de la base de datos de WordPress, el usuario y su contraseña de acceso.  
* `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_PASS`, `WP_ADMIN_EMAIL` --> Estas variables almacenan el título personalizado del sitio web y las credenciales del usuario administrador (distinto de `admin`).  
* `WP_EDITOR_*`, `WP_AUTHOR_*`, `WP_CONTRIBUTOR_*` --> Estas variables definen los nombres de usuario, contraseñas y correos electrónicos de los tres usuarios adicionales con roles de editor, autor y colaborador.  

### 2.2. Script de la pila LEMP (`provision/lemp.sh`)  

* `#!/bin/bash` --> Esta línea del script indica al sistema que el archivo debe ejecutarse utilizando el intérprete de comandos Bash.  
* `export DEBIAN_FRONTEND=noninteractive` --> Esta línea permite que la instalación sea no interactiva, haciendo que no se detenga esperando confirmación del usuario.  
* `if [ -f /vagrant/.env ]; then set -a; source /vagrant/.env; set +a; else ... exit 1; fi` --> Este bloque comprueba si existe el fichero `/vagrant/.env`; si existe, carga y exporta automáticamente todas sus variables en memoria, y si no existe muestra un error y detiene el script.  
* `apt-get update -y` --> Esta línea sirve para actualizar la lista de paquetes y versiones disponibles en los repositorios de Debian 12.  
* `apt-get install -y nginx mariadb-server curl unzip php-fpm php-mysql php-curl php-gd php-mbstring php-xml php-xmlrpc php-soap php-intl php-zip` --> Esta línea instala sin pedir confirmación el servidor web Nginx, el gestor de bases de datos MariaDB, `curl`, `unzip`, PHP-FPM y todas las extensiones PHP requeridas por WordPress.  
* `sed -i 's/^bind-address.*/bind-address = 127.0.0.1/' /etc/mysql/mariadb.conf.d/50-server.cnf` --> Esta línea modifica la configuración de MariaDB para que escuche únicamente en `127.0.0.1`, garantizando que solo sea accesible desde la propia máquina.  
* `systemctl restart mariadb` --> Esta línea reinicia el servicio MariaDB para aplicar el cambio de dirección de escucha.  
* `systemctl enable mariadb` --> Esta línea habilita el servicio MariaDB para que arranque automáticamente al iniciar la máquina virtual.  
* `mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"` --> Esta línea crea la base de datos `wordpress` con codificación UTF-8 (`utf8mb4`) si no existía previamente.  
* `mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"` --> Esta línea crea el usuario de base de datos definido en `.env` restringiendo su conexión exclusivamente desde `localhost`.  
* `mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"` --> Esta línea concede permisos totales al usuario creado únicamente sobre la base de datos de WordPress.  
* `mysql -e "FLUSH PRIVILEGES;"` --> Esta línea recarga la tabla de privilegios de MariaDB para que los permisos entren en vigor al instante.  
* `sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 64M/g' /etc/php/8.2/fpm/php.ini` --> Esta línea aumenta el tamaño máximo permitido para subir archivos en PHP 8.2 de 2 MB a 64 MB.  
* `sed -i 's/post_max_size = 8M/post_max_size = 64M/g' /etc/php/8.2/fpm/php.ini` --> Esta línea amplía el tamaño máximo de datos enviados mediante peticiones POST en PHP 8.2 de 8 MB a 64 MB.  
* `systemctl restart php8.2-fpm` --> Esta línea reinicia el servicio PHP-FPM para que los nuevos límites de subida surtan efecto.  
* `rm -f /etc/nginx/sites-enabled/default` --> Esta línea elimina la configuración del sitio web por defecto de Nginx.  
* `cat << EOF > /etc/nginx/sites-available/wordpress` --> Esta línea crea el fichero de configuración del servidor virtual para WordPress en Nginx, definiendo el puerto `80`, el directorio raíz `/var/www/html/wordpress`, el límite `client_max_body_size 64M;` y el paso de peticiones `.php` al socket `unix:/run/php/php8.2-fpm.sock;`.  
* `ln -sf /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/` --> Esta línea crea un enlace simbólico en `sites-enabled` para habilitar la configuración de WordPress en Nginx.  
* `nginx -t && systemctl restart nginx` --> Esta línea verifica que la sintaxis de configuración de Nginx sea válida y reinicia el servicio.  
* `systemctl enable nginx` --> Esta línea activa el servicio Nginx en el arranque automático del sistema.  

### 2.3. Script de instalación de WordPress (`provision/wordpress.sh`)  

* `#!/bin/bash` --> Esta línea indica que el script se ejecutará con el intérprete Bash.  
* `export DEBIAN_FRONTEND=noninteractive` --> Esta línea evita interacciones manuales durante la ejecución.  
* `source /vagrant/.env` --> Esta línea carga las variables de entorno con los datos del sitio y los usuarios de WordPress.  
* `curl -O https://githubusercontent.com` --> Esta línea descarga el ejecutable oficial de **WP-CLI** para gestionar e instalar WordPress desde la línea de comandos.  
* `chmod +x wp-cli.phar` y `mv wp-cli.phar /usr/local/bin/wp` --> Estas líneas otorgan permisos de ejecución al fichero y lo mueven a `/usr/local/bin/wp` para poder ejecutarlo globalmente como `wp`.  
* `rm -rf /var/www/html/*` y `mkdir -p /var/www/html/wordpress` --> Estas líneas limpian el directorio web por defecto y crean la carpeta donde se alojará WordPress.  
* `cd /var/www/html/wordpress` --> Esta línea sitúa el directorio de trabajo dentro de la carpeta raíz de WordPress.  
* `wp core download --allow-root` --> Esta línea descarga el código fuente oficial de WordPress en el directorio actual.  
* `wp config create --dbname="$DB_NAME" --dbuser="$DB_USER" --dbpass="$DB_PASS" --dbhost="localhost" --allow-root` --> Esta línea genera automáticamente el archivo `wp-config.php` con los parámetros de conexión a MariaDB.  
* `wp core install --url="https://localhost:8443" --title="$WP_TITLE" --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASS" --admin_email="$WP_ADMIN_EMAIL" --skip-email --allow-root` --> Esta línea completa la instalación de WordPress sin pasar por el navegador, configurando el título con mi nombre y el usuario administrador `javier_admin`.  
* `wp language core install es_ES --allow-root` y `wp site switch-language es_ES --allow-root` --> Estas líneas descargan e instalan el idioma español (`es_ES`) y lo establecen como idioma activo del sitio.  
* `wp option update timezone_string "Europe/Madrid" --allow-root` --> Esta línea fija la zona horaria del sitio en `Europe/Madrid`.  
* `wp rewrite structure '/%postname%/' --hard --allow-root` --> Esta línea cambia la estructura de enlaces permanentes para mostrar el nombre de cada entrada en la URL.  
* `wp theme install astra --activate --allow-root` --> Esta línea descarga, instala y activa el tema Astra en sustitución del tema predeterminado.  
* `wp plugin install wordpress-seo classic-editor --activate --allow-root` --> Esta línea instala y activa dos plugins (Yoast SEO y Editor clásico).  
* `wp user create "$WP_EDITOR_USER" "$WP_EDITOR_EMAIL" --role=editor --user_pass="$WP_EDITOR_PASS" --allow-root` --> Esta línea crea el usuario con rol de editor.  
* `wp user create "$WP_AUTHOR_USER" "$WP_AUTHOR_EMAIL" --role=author --user_pass="$WP_AUTHOR_PASS" --allow-root` --> Esta línea crea el usuario con rol de autor.  
* `wp user create "$WP_CONTRIBUTOR_USER" "$WP_CONTRIBUTOR_EMAIL" --role=contributor --user_pass="$WP_CONTRIBUTOR_PASS" --allow-root` --> Esta línea crea el usuario con rol de colaborador.  
* `wp post create --post_type=page --post_title="Página principal" --post_content="Página de Francisco Javier." --post_status=publish --allow-root` --> Esta línea crea y publica una página inicial en WordPress.  
* `wp post create --post_type=post --post_title="Primera entrada" ...` y `wp post create --post_type=post --post_title="Segunda entrada" ...` --> Estas dos líneas crean y publican dos entradas de ejemplo en el blog.  
* `chown -R www-data:www-data /var/www/html/wordpress` --> Esta línea asigna al usuario y grupo `www-data` como propietarios de toda la instalación de WordPress.  
* `chmod -R 644 /var/www/html/wordpress` y `chmod -R +X /var/www/html/wordpress` --> Estas dos líneas asignan permisos `644` a todos los archivos y añaden el permiso de ejecución (`+X`) únicamente a las carpetas para que tengan permisos `755`.  
* `chmod 640 /var/www/html/wordpress/wp-config.php` --> Esta línea establece permisos `640` sobre `wp-config.php` para proteger las credenciales de acceso a la base de datos.  

### 2.4. Script de configuración HTTPS y HTTP/2 (`provision/https.sh`)  

* `#!/bin/bash` y `export DEBIAN_FRONTEND=noninteractive` --> Estas líneas definen el intérprete Bash y el modo no interactivo del script.  
* `mkdir -p /etc/nginx/ssl` --> Esta línea crea el directorio donde se guardarán el certificado SSL y la clave privada.  
* `openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/nginx/ssl/localhost.key -out /etc/nginx/ssl/localhost.crt -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"` --> Esta línea genera un certificado X.509 autofirmado con clave RSA de 2048 bits válido durante 365 días para `localhost`, añadiendo la extensión **SAN** (`DNS:localhost,IP:127.0.0.1`) para su validación en navegadores.  
* `cat << 'EOF' > /etc/nginx/sites-available/wordpress` --> Esta línea sobrescribe la configuración del servidor virtual de Nginx dividiéndola en dos bloques `server`:  
  * `listen 80;` + `return 301 https://localhost:8443$request_uri;` --> Redirige de forma permanente (código 301) todas las peticiones HTTP recibidas en el puerto 80 hacia HTTPS en el puerto mapeado `8443`.  
  * `listen 443 ssl http2;` --> Habilita la escucha segura mediante cifrado SSL/TLS en el puerto 443 junto con el protocolo **HTTP/2**.  
  * `ssl_certificate` y `ssl_certificate_key` --> Indican a Nginx las rutas al certificado público y a la clave privada generados previamente.  
  * `fastcgi_param HTTPS on;` --> Indica a PHP-FPM que el tráfico está cifrado mediante HTTPS para que WordPress gestione correctamente los enlaces y sesiones.  
* `systemctl restart nginx` --> Esta línea reinicia Nginx para aplicar la nueva configuración HTTPS y HTTP/2.  
* `cd /var/www/html/wordpress` --> Esta línea entra en el directorio de WordPress para ejecutar comandos de WP-CLI.  
* `wp option update home 'https://localhost:8443' --allow-root` y `wp option update siteurl 'https://localhost:8443' --allow-root` --> Estas líneas actualizan las direcciones base de WordPress a HTTPS para que todos los recursos, enlaces e imágenes carguen cifrados sin contenido mixto.  
* `wp config set FORCE_SSL_ADMIN true --raw --allow-root` --> Esta línea activa la constante `FORCE_SSL_ADMIN` en `wp-config.php` para forzar el uso exclusivo de HTTPS en el panel de administración.  

### 2.5. Script de refuerzo de seguridad (`provision/security.sh`)  

* `#!/bin/bash` y `export DEBIAN_FRONTEND=noninteractive` --> Estas líneas inician el script en Bash en modo desatendido.  
* `cd /var/www/html/wordpress` --> Esta línea cambia al directorio raíz de WordPress.  
* `wp config set DISALLOW_FILE_EDIT true --raw --allow-root` --> Esta línea define la constante `DISALLOW_FILE_EDIT` a `true` en `wp-config.php`, deshabilitando el editor de código de temas y plugins desde el panel de administración.  
* `sed -i 's/server_name localhost;/server_name localhost;\n    server_tokens off;\n    location = \/xmlrpc.php { deny all; access_log off; log_not_found off; }/g' /etc/nginx/sites-available/wordpress` --> Esta línea inserta la directiva `server_tokens off;` en Nginx para ocultar su número de versión en las cabeceras HTTP y bloquea el acceso a `xmlrpc.php` (`deny all;`) para mitigar ataques de fuerza bruta y denegación de servicio.  
* `nginx -t` y `systemctl restart nginx` --> Estas líneas validan la sintaxis de Nginx y reinician el servidor web para activar las reglas de seguridad.  
* `cat << 'EOF' >> wp-content/themes/astra/functions.php` --> Este bloque añade dos instrucciones al archivo `functions.php` del tema activo:  
  * `remove_action('wp_head', 'wp_generator');` --> Elimina la etiqueta `<meta name="generator">` que expone la versión exacta de WordPress en el código HTML.  
  * `add_filter('the_generator', '__return_empty_string');` --> Suprime también la versión de WordPress en los canales RSS (`/feed/`).  
* `rm -f readme.html license.txt wp-config-sample.php` --> Esta línea borra los ficheros informativos innecesarios de WordPress que revelan detalles sobre la versión instalada.  
* `wp plugin install limit-login-attempts-reloaded --activate --allow-root` --> Esta línea instala y activa el plugin **Limit Login Attempts Reloaded** para limitar los intentos fallidos de inicio de sesión y proteger frente a ataques de fuerza bruta.  
* `chown -R www-data:www-data /var/www/html/wordpress`, `chmod -R 644 /var/www/html/wordpress`, `chmod -R +X /var/www/html/wordpress` y `chmod 640 /var/www/html/wordpress/wp-config.php` --> Estas cuatro líneas reaplican la propiedad y los permisos estrictos (`755` carpetas, `644` ficheros y `640` `wp-config.php`) tras realizar todos los cambios de seguridad.  

## 3. Informe de auditoría con WPScan  

Antes de aplicar el script de refuerzo (`security.sh`) y después de ejecutarlo, se realizó una auditoría de seguridad desde el equipo anfitrión mediante la herramienta WPScan con el comando:  

wpscan --url https://localhost:8443 --disable-tls-checks  

Resultado antes de la seguridad  

![Resultado de WPScan antes de la seguridad](Imágenes/Captura5.png)  
![Resultado de WPScan antes de la seguridad 2](Imágenes/Captura6.png)  

Resultado despues de la seguridad  

![Resultado de WPScan despues de la seguridad](Imágenes/Captura8.png)  
![Resultado de WPScan despues de la seguridad](Imágenes/Captura9.png)  

| Hallazgo | Riesgo | Medida aplicada | Resultado después |
| :--- | :---: | :--- | :--- |
| **Versión del servidor web expuesta** en la cabecera HTTP (`server: nginx/1.22.1`). | Bajo / Informativo | Activación de `server_tokens off;` en la configuración del servidor virtual de Nginx. | **Mitigado.** La cabecera HTTP únicamente devuelve `server: nginx` sin mostrar la versión exacta. |
| **Fichero `readme.html` accesible** públicamente desde el navegador (`https://localhost:8443/readme.html`). | Bajo / Informativo | Eliminación de `readme.html`, `license.txt` y `wp-config-sample.php` mediante `rm -f`. | **Mitigado.** El fichero ya no existe (devuelve error `404 Not Found`) y no aparece en el escaneo de WPScan. |
| **Versión de WordPress (7.2) identificada** de forma pasiva mediante la etiqueta `<generator>` en HTML y canales RSS (`/feed/`). | Medio / Informativo | Eliminación de `wp_generator` en `wp_head` y filtro `the_generator` vacío en `functions.php`. | **Mitigado.** WPScan deja de detectar la versión mediante *RSS Generator* y cabeceras HTML. |
| **Interfaz `xmlrpc.php` habilitada** (`https://localhost:8443/xmlrpc.php`), expuesta a ataques de fuerza bruta y *Pingback*. | Medio | Bloqueo del acceso a `/xmlrpc.php` mediante `deny all;` en la configuración de Nginx. | **Mitigado.** Cualquier petición a `xmlrpc.php` es denegada por el servidor web. |
| **Ausencia de límite de intentos de inicio de sesión** y **editor de código activo** en el panel de administración. | Alto / Medio | Instalación del plugin *Limit Login Attempts Reloaded* y definición de `DISALLOW_FILE_EDIT` a `true`. | **Mitigado.** Se bloquean los intentos reiterados de acceso y desaparece el editor de temas/plugins del menú Apariencia. |

## 4. Comprobaciones de funcionamiento  

Una vez finalizado el despliegue automático mediante `vagrant up`, se realizaron diversas comprobaciones tanto desde la terminal como desde el navegador web para verificar el estado de la máquina virtual, los servicios, los permisos y las funcionalidades de WordPress:  

* **Estado de la máquina virtual, nombre de host y servicios activos (`nginx`, `php8.2-fpm` y `mariadb`):**  

![Estado de la máquina virtual](Imágenes/Captura10.png)  
![Hostname y servicios LEMP activos](Imágenes/Captura11.png)  

* **Verificación de permisos (`755` en carpetas, `644` en ficheros y `640` en `wp-config.php`), listado de usuarios con sus roles y plugins activos mediante WP-CLI:**  

![Permisos, usuarios y plugins con WP-CLI](Imágenes/Captura12.png)  

* **Acceso por HTTPS (`https://localhost:8443`), portada personalizada con mi nombre y verificación del certificado SSL autofirmado (`CN=localhost`):**  

![Portada de WordPress en HTTPS](Imágenes/Captura13.png)  
![Información del certificado SSL en Firefox](Imágenes/Captura14.png)   

* **Panel de administración como `javier_admin` (con *Limit Login Attempts Reloaded* activo), ausencia del editor de archivos en el menú *Apariencia* y límite de subida ampliado a 64 MB en *Medios*:**  
 
![Menú Apariencia sin editor de archivos](Imágenes/Captura15.png)  
![Límite de subida de 64 MB en Medios](Imágenes/Captura16.png)  

* **Comprobación de permisos del usuario colaborador (`javier_colaborador`), donde no puede publicar directamente sino únicamente enviar entradas para revisión:**  

![Vista de colaborador con botón Enviar para revisión](Imágenes/Captura17.png)  

Antes de aplicar la seguridad podemos ver el html de wordpress por defecto si escribimos la URl en el navegador, eso lo tendremos que eliminar por seguridad.  

![Visualización del fichero .html de wordpress antes de aplicar la seguridad](Imágenes/Captura4.png) 

## 5. Problemas encontrados y cómo se resolvieron

1. **Error de virtualización en VirtualBox (`VERR_VMX_IN_VMX_ROOT_MODE`):**  
   * *Problema:* Al lanzar por primera vez `vagrant up` en el equipo anfitrión con Linux Mint, VirtualBox no permitía arrancar la máquina virtual porque el módulo `kvm_intel` del kernel de Linux tenía bloqueada la virtualización por hardware del procesador.  
   * *Solución:* Se descargó temporalmente dicho módulo del kernel ejecutando `sudo modprobe -r kvm_intel` en la terminal del anfitrión, tras lo cual `vagrant up` arrancó la máquina virtual sin problemas.  
2. **Error de paquete de idioma en WP-CLI (`The requested locale (es_ES) was not found`):**  
   * *Problema:* Al ejecutar `wp core download --locale=es_ES`, WP-CLI devolvía un error indicando que no encontraba el paquete empaquetado directamente en español para la versión descargada.  
   * *Solución:* Se descargó primero el núcleo base de WordPress (`wp core download --allow-root`) y, tras completar la instalación, se descargó y activó el idioma español mediante `wp language core install es_ES` y `wp site switch-language es_ES`.   

![Error de locale es_ES en WP-CLI](Imágenes/Captura1.png)  

3. **Incompatibilidad de versión de PHP con el plugin `contact-form-7`:**  
   * *Problema:* Al intentar instalar la última versión de `contact-form-7`, WP-CLI abortaba la instalación indicando que requería PHP 8.3 como mínimo, mientras que Debian 12 incorpora de serie PHP 8.2.  
   * *Solución:* Se sustituyó por el plugin **Editor clásico (`classic-editor`)**, totalmente compatible con PHP 8.2, cumpliendo el requisito de contar con al menos dos plugins instalados y activados junto a Yoast SEO.  
4. **Fallo al descomentar `server_tokens off;` en `/etc/nginx/nginx.conf`:**  
   * *Problema:* Inicialmente se intentó activar `server_tokens off;` mediante `sed` sobre `/etc/nginx/nginx.conf`, pero no surtió efecto porque la línea comentada contenía un tabulador tras la almohadilla (`#	server_tokens off;`), por lo que WPScan seguía mostrando `nginx/1.22.1`.  
   * *Solución:* Se inyectó `server_tokens off;` directamente dentro del bloque `server` del fichero `/etc/nginx/sites-available/wordpress`, garantizando que Nginx oculte su versión en todas las respuestas.  


## 6. Bibliografía  

* **Documentación oficial de Vagrant:** https://hashicorp.com  
* **Manual de comandos de WP-CLI:** https://wordpress.org  
* **Documentación oficial de Nginx (HTTPS y HTTP/2):** https://nginx.org  
* **Guía oficial de endurecimiento (Hardening) de WordPress:** https://wordpress.org  

### Uso de herramientas de Inteligencia Artificial  
* **Herramienta utilizada:** Gemini (Google).  
* **Fecha:** 13 de diciembre de 2026.  
* **Finalidad:** Apoyo en la depuración de errores durante el aprovisionamiento con WP-CLI y VirtualBox, verificación de sintaxis en los scripts Bash.  
### 2.1. Configuración de la máquina virtual (`Vagrantfile` y `.env`)  

