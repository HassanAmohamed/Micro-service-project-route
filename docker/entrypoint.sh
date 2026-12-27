#!/bin/sh
set -eu
s=/run/secrets
if [ -f $s/redis_password ]; then export REDIS_URL="redis://:$(cat $s/redis_password)@redis:6379"; fi
if [ -f $s/db_password ]; then export DATABASE_URL="postgres://app:$(cat $s/db_password)@postgres:5432/$DB_NAME"; fi
if [ -f $s/jwt_secret ]; then export JWT_SECRET="$(cat $s/jwt_secret)"; fi
if [ -f $s/internal_token ]; then export INTERNAL_TOKEN="$(cat $s/internal_token)"; fi
if [ -f $s/admin_password ]; then export ADMIN_PASSWORD="$(cat $s/admin_password)"; fi
exec "$@"