#!/bin/bash

DB_NAME="cabin_parser_dump"

read -r -p "This will delete database '$DB_NAME'. Type YES to continue: " CONFIRM
if [[ "$CONFIRM" != "YES" ]]; then
  echo "Operation cancelled."
  exit 1
fi

echo "Deleting database $DB_NAME..."
docker exec -e PGPASSWORD=root cabin-parser-db \
  dropdb --if-exists --force -U root "$DB_NAME"
echo "DATABASE DELETED"
