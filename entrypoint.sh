#!/bin/sh

set -e

if [ -n "$PB_ADMIN_EMAIL" ] && [ -n "$PB_ADMIN_PASSWORD" ]; then
  pocketbase superuser upsert $PB_ADMIN_EMAIL $PB_ADMIN_PASSWORD
fi

exec "$@"
