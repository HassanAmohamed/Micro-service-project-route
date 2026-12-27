#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
kubectl apply -f k8s/namespace.yaml
kubectl -n microshop create secret generic app-secrets --from-file=secrets/db_password --from-file=secrets/redis_password --from-file=secrets/jwt_secret --from-file=secrets/internal_token --from-file=secrets/admin_password --dry-run=client -o yaml | kubectl apply -f -
kubectl -n microshop create configmap postgres-init --from-file=infra/postgres/init.sql --dry-run=client -o yaml | kubectl apply -f -