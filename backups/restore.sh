#!/bin/bash

# Variables
DB_NAME="cabin_parser"
DB_USER="root"

read -r -p "This will restore the backup into cabin_parser_dump. Type YES to continue: " CONFIRM
if [[ "$CONFIRM" != "YES" ]]; then
  echo "Operation cancelled."
  exit 1
fi

docker exec -e PGPASSWORD=root cabin-parser-db \
  createdb -U root cabin_parser_dump

echo "Restoring from backup..."
docker exec -i -e PGPASSWORD=root cabin-parser-db \
  pg_restore -U root -d cabin_parser_dump < backup_20260925.dump
echo "RESTORING DONE"
