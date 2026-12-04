# Containerización de Agenda Clara con Docker

## 1. Objetivo

Containerizar Agenda Clara para disponer de un entorno de ejecución reproducible, facilitar su despliegue y aislar las dependencias de la aplicación.

## 2. Arquitectura implementada

La solución utiliza una imagen Docker multi-stage basada en Node.js 24.

- **Frontend:** aplicación Angular compilada durante la construcción de la imagen.
- **Backend:** API REST desarrollada con Node.js y Express.
- **Base de datos:** SQLite mediante better-sqlite3.
- **Persistencia:** volumen Docker nombrado para conservar los datos de SQLite.
- **Orquestación:** Docker Compose para construir, iniciar y administrar el servicio.

El contenedor utiliza internamente el puerto 3000 y publica el puerto 3001 en el equipo anfitrión.

## 3. Archivos de configuración

| Archivo | Responsabilidad |
|---|---|
| Dockerfile | Define las etapas de construcción y la imagen de producción. |
| docker-compose.yml | Configura el servicio, los puertos, las variables y el volumen. |
| .dockerignore | Excluye archivos innecesarios del contexto de construcción. |

## 4. Construcción y ejecución

Requisitos: Docker Desktop instalado y su motor en ejecución.

Desde la raíz del repositorio:

```bash
docker compose config
docker compose build
docker compose up -d
docker compose ps
```

La aplicación queda disponible en:

- Frontend: http://localhost:3001
- API Health: http://localhost:3001/api/health

Para consultar los registros:

```bash
docker compose logs -f agenda-clara
```

## 5. Persistencia de datos

La base de datos se almacena dentro del contenedor en `/data/agenda-clara.db`, mediante la variable `DB_PATH`.

Docker Compose monta un volumen nombrado en `/data`. Esto permite conservar la información aunque el contenedor sea detenido, reiniciado o eliminado y recreado.

Comandos de comprobación:

```bash
docker volume ls
docker compose restart agenda-clara
docker compose down
docker compose up -d
```

Después de reiniciar o recrear el contenedor, se debe consultar nuevamente la API de servicios para comprobar que el registro de prueba continúa disponible.

**Importante:** `docker compose down` conserva el volumen. No utilizar `docker compose down -v` ni comandos de limpieza de volúmenes durante la validación de persistencia.

## 6. Validación técnica realizada

Se realizaron las siguientes comprobaciones:

- Construcción de la imagen Docker.
- Inicio del servicio mediante Docker Compose.
- Verificación del estado del contenedor.
- Consulta del endpoint `/api/health`.
- Acceso al frontend desde el navegador.
- Consulta de servicios mediante la API.
- Reinicio del contenedor y comprobación de persistencia.
- Eliminación y recreación del contenedor sin eliminar el volumen.
- Comprobación de que el registro de prueba continúa disponible.

El registro utilizado para validar la persistencia fue `PRUEBA PERSISTENCIA DOCKER`.

## 7. Evidencias

Las capturas de pantalla de la implementación y las pruebas se encuentran en `Evidencias_Docker/`.

| Evidencia | Descripción |
|---|---|
| 01_Contenedor_Volumen_Imagen.png | Contenedor, volumen e imagen Docker. |
| 02_Registro_Servicio_SQLite.png | Registro de prueba almacenado. |
| 03_API_Health.png | Estado de la API y conexión con la base de datos. |
| 04_Frontend_Agenda_Clara.png | Aplicación ejecutándose en el navegador. |
| 05_Reinicio_Contenedor.png | Reinicio del contenedor. |
| 06_Persistencia_Post_Reinicio.png | Registro disponible después del reinicio. |
| 07_Eliminacion_Contenedor_Sin_Volumen.png | Eliminación del contenedor sin eliminar el volumen. |
| 08_Persistencia_Post_Recreacion.png | Registro disponible después de recrear el contenedor. |

## 8. Consideraciones

La configuración documentada corresponde al entorno local containerizado de Agenda Clara, utilizando Express y SQLite. No reemplaza ni modifica la configuración de despliegue existente en Cloudflare.

La persistencia depende de conservar el volumen Docker nombrado. Si se elimina expresamente ese volumen, los datos almacenados en él dejan de estar disponibles.