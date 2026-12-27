#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p secrets
for name in db_password redis_password jwt_secret internal_token admin_password; do
  [ -f "secrets/$name" ] && continue
  head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "secrets/$name"
  chmod 644 "secrets/$name"
done
echo "secrets ready"