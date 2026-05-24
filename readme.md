# Database Backups

Sistema automatizado de backups para bases de datos MongoDB y PostgreSQL con almacenamiento en Amazon S3.

## Descripción

Este proyecto proporciona un contenedor Docker que realiza backups de:
- **MongoDB**: Usando `mongodump` con soporte para múltiples colecciones en paralelo
- **PostgreSQL**: Usando `pg_dump` con flags para incluir blobs y metadatos
- **Ambas**: Ejecuta backups de MongoDB y PostgreSQL simultáneamente

### Características

- Compresión paralela con `pigz`
- Subida opcional a S3 con credenciales individuales
- Control opcional para eliminar archivos después de subir a S3
- Limpieza opcional de backups más antiguos de 2 semanas
- Soporte para múltiples versiones de bases de datos
- Contenedor ligero basado en Alpine Linux

## Requisitos

- Docker instalado
- Acceso a las bases de datos (MongoDB y/o PostgreSQL)
- Credenciales de AWS S3 (Access Key e Secret Key)
- Carpetas locales para almacenar backups (opcional, si no usas S3)

## Construcción

### Con Docker directamente

```bash
docker build -t backup-tool backups/
```

### Con Make (recomendado)

```bash
make build
```

Para ver todos los comandos disponibles:

```bash
make help
```

## Ejecución

### Variables de entorno requeridas

#### Generales
- `BACKUP_TYPE`: Tipo de backup a realizar (`mongo`, `postgres`, o `all`)
- `UPLOAD_TO_S3`: Habilitar subida a S3 (`true` o `false`, por defecto: `false`)
- `DELETE_AFTER_UPLOAD`: Eliminar archivo local después de subir a S3 (`true` o `false`, por defecto: `true`)
- `CLEANUP_OLD_BACKUPS`: Eliminar backups más antiguos de 2 semanas de S3 (`true` o `false`, por defecto: `true`)

#### S3 (solo si UPLOAD_TO_S3=true)
- `S3_BUCKET`: Nombre del bucket S3
- `S3_DIRECTORY`: Directorio dentro del bucket (ej: `mongo-backups/`)
- `S3_ACCESS_KEY`: Access Key de AWS
- `S3_SECRET_KEY`: Secret Key de AWS

#### MongoDB
- `MONGO_HOST`: Host y puerto de MongoDB (ej: `localhost:27017`)
- `MONGO_USER`: Usuario de MongoDB
- `MONGO_PASSWORD`: Contraseña de MongoDB
- `MONGO_DB`: Nombre de la base de datos
- `MONGO_AUTH_DB`: Base de datos de autenticación (por defecto: `admin`)
- `MONGO_NUM_PARALLEL_COLLECTIONS`: Número de colecciones en paralelo (por defecto: `16`)

#### PostgreSQL
- `PGHOST`: Host de PostgreSQL
- `PGPORT`: Puerto de PostgreSQL (por defecto: `5432`)
- `PGUSER`: Usuario de PostgreSQL
- `PGPASSWORD`: Contraseña de PostgreSQL
- `PGDATABASE`: Nombre de la base de datos

### Usando Make

El proyecto incluye un `Makefile` con comandos simplificados:

```bash
# Ver todos los comandos disponibles
make help

# Construir la imagen
make build

# Ejecutar backup de MongoDB
make run-mongo MONGO_HOST=... MONGO_USER=... [variables...]

# Ejecutar backup de PostgreSQL
make run-postgres PGHOST=... PGUSER=... [variables...]

# Ejecutar backups de ambas bases de datos
make run-all MONGO_HOST=... MONGO_USER=... PGHOST=... [variables...]

# Limpiar contenedores e imagen
make clean
```

## Ejemplos de uso

### Backup de MongoDB

#### Sin subida a S3 (solo local)

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=mongo \
  -e MONGO_HOST=localhost:27017 \
  -e MONGO_USER=tu_usuario \
  -e MONGO_PASSWORD=tu_contraseña \
  -e MONGO_DB=tu_base_datos \
  -e MONGO_AUTH_DB=admin \
  -v /ruta/local/mongo:/backup \
  backup-tool
```

#### Con subida a S3

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=mongo \
  -e MONGO_HOST=localhost:27017 \
  -e MONGO_USER=tu_usuario \
  -e MONGO_PASSWORD=tu_contraseña \
  -e MONGO_DB=tu_base_datos \
  -e MONGO_AUTH_DB=admin \
  -e UPLOAD_TO_S3=true \
  -e DELETE_AFTER_UPLOAD=true \
  -e S3_BUCKET=tu_bucket \
  -e S3_DIRECTORY=mongo-backups/ \
  -e S3_ACCESS_KEY=tu_access_key \
  -e S3_SECRET_KEY=tu_secret_key \
  -v /ruta/local/mongo:/backup \
  backup-tool
```

**Con Make (sin S3):**

```bash
make run-mongo \
  MONGO_HOST=localhost:27017 \
  MONGO_USER=tu_usuario \
  MONGO_PASSWORD=tu_contraseña \
  MONGO_DB=tu_base_datos \
  BACKUP_DIR=/ruta/local
```

**Con Make (con S3):**

```bash
make run-mongo \
  MONGO_HOST=localhost:27017 \
  MONGO_USER=tu_usuario \
  MONGO_PASSWORD=tu_contraseña \
  MONGO_DB=tu_base_datos \
  UPLOAD_TO_S3=true \
  DELETE_AFTER_UPLOAD=true \
  S3_BUCKET=tu_bucket \
  S3_DIRECTORY=mongo-backups/ \
  S3_ACCESS_KEY=tu_access_key \
  S3_SECRET_KEY=tu_secret_key \
  BACKUP_DIR=/ruta/local
```

### Backup de PostgreSQL

#### Sin subida a S3 (solo local)

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=postgres \
  -e PGHOST=localhost \
  -e PGPORT=5432 \
  -e PGUSER=tu_usuario \
  -e PGPASSWORD=tu_contraseña \
  -e PGDATABASE=tu_base_datos \
  -v /ruta/local/postgres:/backup \
  backup-tool
```

#### Con subida a S3

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=postgres \
  -e PGHOST=localhost \
  -e PGPORT=5432 \
  -e PGUSER=tu_usuario \
  -e PGPASSWORD=tu_contraseña \
  -e PGDATABASE=tu_base_datos \
  -e UPLOAD_TO_S3=true \
  -e DELETE_AFTER_UPLOAD=true \
  -e S3_BUCKET=tu_bucket \
  -e S3_DIRECTORY=postgres-backups/ \
  -e S3_ACCESS_KEY=tu_access_key \
  -e S3_SECRET_KEY=tu_secret_key \
  -v /ruta/local/postgres:/backup \
  backup-tool
```

**Con Make (sin S3):**

```bash
make run-postgres \
  PGHOST=localhost \
  PGPORT=5432 \
  PGUSER=tu_usuario \
  PGPASSWORD=tu_contraseña \
  PGDATABASE=tu_base_datos \
  BACKUP_DIR=/ruta/local
```

**Con Make (con S3):**

```bash
make run-postgres \
  PGHOST=localhost \
  PGPORT=5432 \
  PGUSER=tu_usuario \
  PGPASSWORD=tu_contraseña \
  PGDATABASE=tu_base_datos \
  UPLOAD_TO_S3=true \
  DELETE_AFTER_UPLOAD=true \
  S3_BUCKET=tu_bucket \
  S3_DIRECTORY=postgres-backups/ \
  S3_ACCESS_KEY=tu_access_key \
  S3_SECRET_KEY=tu_secret_key \
  BACKUP_DIR=/ruta/local
```

### Backup de ambas bases de datos

#### Sin subida a S3 (solo local)

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=all \
  -e MONGO_HOST=localhost:27017 \
  -e MONGO_USER=tu_usuario_mongo \
  -e MONGO_PASSWORD=tu_contraseña_mongo \
  -e MONGO_DB=tu_base_datos_mongo \
  -e MONGO_AUTH_DB=admin \
  -e PGHOST=localhost \
  -e PGPORT=5432 \
  -e PGUSER=tu_usuario_postgres \
  -e PGPASSWORD=tu_contraseña_postgres \
  -e PGDATABASE=tu_base_datos_postgres \
  -v /ruta/local/backups:/backup \
  backup-tool
```

#### Con subida a S3

```bash
docker run \
  --network host \
  -e BACKUP_TYPE=all \
  -e MONGO_HOST=localhost:27017 \
  -e MONGO_USER=tu_usuario_mongo \
  -e MONGO_PASSWORD=tu_contraseña_mongo \
  -e MONGO_DB=tu_base_datos_mongo \
  -e MONGO_AUTH_DB=admin \
  -e PGHOST=localhost \
  -e PGPORT=5432 \
  -e PGUSER=tu_usuario_postgres \
  -e PGPASSWORD=tu_contraseña_postgres \
  -e PGDATABASE=tu_base_datos_postgres \
  -e UPLOAD_TO_S3=true \
  -e DELETE_AFTER_UPLOAD=true \
  -e S3_BUCKET=tu_bucket \
  -e S3_DIRECTORY=backups/ \
  -e S3_ACCESS_KEY=tu_access_key \
  -e S3_SECRET_KEY=tu_secret_key \
  -v /ruta/local/backups:/backup \
  backup-tool
```

**Con Make (sin S3):**

```bash
make run-all \
  MONGO_HOST=localhost:27017 \
  MONGO_USER=tu_usuario_mongo \
  MONGO_PASSWORD=tu_contraseña_mongo \
  MONGO_DB=tu_base_datos_mongo \
  PGHOST=localhost \
  PGPORT=5432 \
  PGUSER=tu_usuario_postgres \
  PGPASSWORD=tu_contraseña_postgres \
  PGDATABASE=tu_base_datos_postgres \
  BACKUP_DIR=/ruta/local
```

**Con Make (con S3):**

```bash
make run-all \
  MONGO_HOST=localhost:27017 \
  MONGO_USER=tu_usuario_mongo \
  MONGO_PASSWORD=tu_contraseña_mongo \
  MONGO_DB=tu_base_datos_mongo \
  PGHOST=localhost \
  PGPORT=5432 \
  PGUSER=tu_usuario_postgres \
  PGPASSWORD=tu_contraseña_postgres \
  PGDATABASE=tu_base_datos_postgres \
  UPLOAD_TO_S3=true \
  DELETE_AFTER_UPLOAD=true \
  S3_BUCKET=tu_bucket \
  S3_DIRECTORY=backups/ \
  S3_ACCESS_KEY=tu_access_key \
  S3_SECRET_KEY=tu_secret_key \
  BACKUP_DIR=/ruta/local
```

## Notas importantes

- **Compresión con pigz**: Se utiliza `pigz` para compresión paralela, lo que mejora significativamente el rendimiento en sistemas multi-núcleo
- **Network host**: El flag `--network host` permite que el contenedor acceda a servicios en localhost del host
- **Volúmenes**: Los backups se guardan en `/backup` dentro del contenedor, montado a tu sistema local
- **Limpieza opcional**: Los archivos más antiguos de 2 semanas se pueden eliminar automáticamente de S3 con `CLEANUP_OLD_BACKUPS=true` (solo si `UPLOAD_TO_S3=true`)
- **Opcionalidad de S3**: Puedes usar la herramienta solo para generar backups locales sin subir a S3
- **Control de eliminación**: Con `DELETE_AFTER_UPLOAD=false` puedes mantener copias locales además de subirlas a S3
- **Control de limpieza**: Con `CLEANUP_OLD_BACKUPS=false` los backups antiguos se mantienen en S3
- **Credenciales de AWS**: Usar credenciales específicas de IAM con permisos solo para el bucket necesario

## Logs

Para ver los logs del backup en tiempo real:

```bash
docker logs -f <container_id>
```

Obtén el `container_id` con:

```bash
docker ps
```

## Troubleshooting

### Error de conexión a MongoDB/PostgreSQL
- Verifica que el host y puerto sean correctos
- Si está en otro contenedor, usa `--network host` o el nombre del contenedor
- Verifica las credenciales

### Error en upload a S3
- Verifica que las credenciales de AWS sean válidas
- Asegúrate de que el bucket existe
- Verifica que las credenciales tengan permisos de lectura/escritura en S3

### Licencia

Este proyecto está licenciado bajo la [Licencia Apache 2.0](LICENSE).
