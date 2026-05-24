#!/usr/bin/env bash
set -euo pipefail

: "${BACKUP_TYPE:?Debe definir BACKUP_TYPE: mongo | postgres | all}"

# Configuración de S3 (opcional)
: "${UPLOAD_TO_S3:=false}"
: "${DELETE_AFTER_UPLOAD:=true}"
: "${CLEANUP_OLD_BACKUPS:=false}"

if [ "${UPLOAD_TO_S3}" = "true" ]; then
  : "${S3_BUCKET:?Debe definir S3_BUCKET cuando UPLOAD_TO_S3=true}"
  : "${S3_DIRECTORY:?Debe definir S3_DIRECTORY cuando UPLOAD_TO_S3=true}"
  : "${S3_ACCESS_KEY:?Debe definir S3_ACCESS_KEY cuando UPLOAD_TO_S3=true}"
  : "${S3_SECRET_KEY:?Debe definir S3_SECRET_KEY cuando UPLOAD_TO_S3=true}"
fi

BACKUP_DIR=${BACKUP_DIR:-/backup}
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

upload_to_s3() {
  local file="$1"
  
  if [ "${UPLOAD_TO_S3}" != "true" ]; then
    echo "Subida a S3 deshabilitada. Backup guardado en: ${file}"
    return 0
  fi

  local filename=$(basename "$file")
  echo "Subiendo ${filename} a S3..."

  export AWS_ACCESS_KEY_ID="${S3_ACCESS_KEY}"
  export AWS_SECRET_ACCESS_KEY="${S3_SECRET_KEY}"

  # Subir archivo a S3
  aws s3 cp "${file}" "s3://${S3_BUCKET}/${S3_DIRECTORY}${filename}"
  
  # Eliminar archivo local si DELETE_AFTER_UPLOAD está habilitado
  if [ "${DELETE_AFTER_UPLOAD}" = "true" ]; then
    rm -f "${file}"
    echo "Archivo local eliminado después de subir a S3"
  fi

  # Limpiar archivos más antiguos de 2 semanas (si está habilitado)
  if [ "${CLEANUP_OLD_BACKUPS}" = "true" ]; then
    echo "Limpiando backups más antiguos de 2 semanas..."
    local cutoff_timestamp=$(($(date +%s) - 14*24*60*60))

    aws s3 ls "s3://${S3_BUCKET}/${S3_DIRECTORY}" | while read -r line; do
      local file_date=$(echo "$line" | awk '{print $1}')
      local file_time=$(echo "$line" | awk '{print $2}')
      local file_name=$(echo "$line" | awk '{print $4}')
      local file_timestamp=$(date -d "$file_date $file_time" +%s 2>/dev/null || date +%s)

      if [ "$file_timestamp" -lt "$cutoff_timestamp" ]; then
        echo "Eliminando: $file_name"
        aws s3 rm "s3://${S3_BUCKET}/${S3_DIRECTORY}${file_name}"
      fi
    done
  else
    echo "Limpieza de backups antiguos deshabilitada"
  fi
}

# === MONGO BACKUP ===
mongo_backup() {
  echo "=== Iniciando backup de MongoDB ==="
  : "${MONGO_HOST:?Debe definir MONGO_HOST}"
  : "${MONGO_USER:?Debe definir MONGO_USER}"
  : "${MONGO_PASSWORD:?Debe definir MONGO_PASSWORD}"
  : "${MONGO_DB:?Debe definir MONGO_DB}"
  : "${MONGO_AUTH_DB:=admin}"
  : "${MONGO_NUM_PARALLEL_COLLECTIONS:=16}"
  local mongo_file="${BACKUP_DIR}/mongo_backup_${DATE}"
  local mongo_file_compressed="${mongo_file}.gz"

  # Crear dump sin comprimir primero
  mongodump --authenticationDatabase "${MONGO_AUTH_DB}" \
    -u "${MONGO_USER}" \
    -p "${MONGO_PASSWORD}" \
    --db "${MONGO_DB}" \
    --host "${MONGO_HOST}" \
    --numParallelCollections="${MONGO_NUM_PARALLEL_COLLECTIONS}" \
    --archive="${mongo_file}"

  # Comprimir con pigz
  echo "Comprimiendo backup con pigz..."
  pigz "${mongo_file}"
  
  upload_to_s3 "${mongo_file_compressed}"
  echo "=== Backup de MongoDB completado ==="
}

# === POSTGRES BACKUP ===
postgres_backup() {
  echo "=== Iniciando backup de PostgreSQL ==="
  : "${PGHOST:?Debe definir PGHOST}"
  : "${PGUSER:?Debe definir PGUSER}"
  : "${PGPASSWORD:?Debe definir PGPASSWORD}"
  : "${PGDATABASE:?Debe definir PGDATABASE}"
  : "${PGPORT:=5432}"
  local pg_file="${BACKUP_DIR}/pg_backup_${PGDATABASE}_${DATE}.sql"

  PGPASSWORD="${PGPASSWORD}" pg_dump -h "${PGHOST}" -p "${PGPORT}" -U "${PGUSER}" -F p -b -v -x -O -f "${pg_file}" "${PGDATABASE}"
  
  # Comprimir con pigz
  echo "Comprimiendo backup con pigz..."
  pigz "${pg_file}"
  
  upload_to_s3 "${pg_file}.gz"
  echo "=== Backup de PostgreSQL completado ==="
}

# === CONTROLADOR PRINCIPAL ===
case "${BACKUP_TYPE}" in
  mongo)
    mongo_backup
    ;;
  postgres)
    postgres_backup
    ;;
  all)
    postgres_backup
    mongo_backup
    ;;
  *)
    echo "Error: BACKUP_TYPE debe ser 'mongo', 'postgres' o 'all'."
    exit 1
    ;;
esac

echo "=== Backup(s) finalizado(s) exitosamente ==="
