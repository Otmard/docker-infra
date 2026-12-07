# Otmar-dev: infraestructura local compartida

Servicios de desarrollo reutilizables e independientes de cualquier aplicación: PostgreSQL, Redis, Logto y RustFS (almacenamiento de objetos compatible con S3). Cada proyecto consumidor define su propia configuración, base de datos/usuario, aplicación de Logto y bucket.

## Inicio

```powershell
Copy-Item .env.example .env
# Cambia las contraseñas de .env antes de iniciar.
docker compose config
docker compose up -d
docker compose ps
```

No ejecutes `docker compose down -v`: elimina permanentemente los datos persistidos de esta infraestructura. Para detenerla sin borrar datos, usa `docker compose stop`.

## Servicios

| Servicio | URL desde el host | Puerto host por defecto |
|---|---|---:|
| PostgreSQL | `localhost` | 5432 |
| Redis | `localhost` | 6379 |
| Logto | `http://localhost:3001` | 3001 |
| Logto Admin | `http://localhost:3002` | 3002 |
| Almacenamiento de objetos S3 | `http://localhost:9000` | 9000 |
| Consola RustFS | `http://localhost:9001` | 9001 |

Se usan los puertos estándar de cada servicio. Si alguno está ocupado, cambia su variable en `.env` y actualiza la URL del servicio en el proyecto consumidor si corresponde.

## Conectar un proyecto

1. Crea una base y usuario propios para la aplicación. Con los valores de `.env`, ejecuta una vez (sustituye identificadores y contraseñas):

   ```powershell
   docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d postgres'
   ```

   ```sql
   CREATE ROLE app_usuario LOGIN PASSWORD 'contraseña_local';
   CREATE DATABASE app_base OWNER app_usuario;
   ```

2. Crea una aplicación separada en Logto Admin para cada proyecto y configura allí sus callback/redirect URLs.
3. Asigna un bucket separado en RustFS y una base lógica/prefijo separado en Redis.
4. Guarda las URLs, credenciales y configuración específicas en el `.env.local` del proyecto consumidor, no en este Compose ni en el repositorio compartido.

El init script solo crea la base y el usuario requeridos por el servicio compartido Logto al inicializar un volumen PostgreSQL nuevo. No contiene referencias ni aprovisionamiento para aplicaciones consumidoras.

RustFS ofrece la API S3 para desarrollo local y usa un volumen propio. No importa automáticamente datos de una instalación anterior de MinIO; no borres volúmenes antiguos si necesitas conservarlos. Las contraseñas de `.env.example` son marcadores de posición, no credenciales para producción.

PostgreSQL se publica únicamente en 127.0.0.1 por defecto; así queda accesible desde el equipo local sin exponer el puerto a otras interfaces. El puerto de host se controla con POSTGRES_PORT en .env.
