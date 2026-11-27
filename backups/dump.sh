#!/bin/bash

# Variables
DB_NAME="cabin_parser_dump"
DB_USER="root"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_FILE="$SCRIPT_DIR/backup_$(date +%Y%m%d).dump"

echo "Creating a backup..."
docker exec -e PGPASSWORD=root cabin-parser-db \
  pg_dump -U "$DB_USER" -d "$DB_NAME" -F c > "$BACKUP_FILE"
echo "BACKUP DONE"
