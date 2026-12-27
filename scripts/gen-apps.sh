#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
out=k8s/apps.yaml
: > $out

sec() { echo "            - { name: $1, valueFrom: { secretKeyRef: { name: app-secrets, key: $2 } } }"; }
val() { echo "            - { name: $1, value: \"$2\" }"; }
common() { sec REDIS_PASSWORD redis_password; val REDIS_URL 'redis://:$(REDIS_PASSWORD)@redis:6379'; sec INTERNAL_TOKEN internal_token; }
db() { sec DB_PASSWORD db_password; val DATABASE_URL "postgres://app:\$(DB_PASSWORD)@postgres:5432/$1"; }

app() { # name port, env lines on stdin
  cat >> $out <<EOF
---
apiVersion: v1
kind: Service
metadata: { name: $1, namespace: microshop }
spec:
  selector: { app: $1 }
  ports: [{ port: $2 }]
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: $1, namespace: microshop }
spec:
  replicas: 2
  selector: { matchLabels: { app: $1 } }
  template:
    metadata: { labels: { app: $1 } }
    spec:
      enableServiceLinks: false
      automountServiceAccountToken: false
      imagePullSecrets: [{ name: ghcr-pull }]
      securityContext: { runAsNonRoot: true, runAsUser: 1000, runAsGroup: 1000, seccompProfile: { type: RuntimeDefault } }
      containers:
        - name: $1
          image: $1
          ports: [{ containerPort: $2 }]
          env:
$(val PORT $2; cat)
          securityContext: { allowPrivilegeEscalation: false, readOnlyRootFilesystem: true, capabilities: { drop: [ALL] } }
          resources: { requests: { cpu: 50m, memory: 64Mi }, limits: { cpu: 300m, memory: 256Mi } }
          readinessProbe:
            httpGet:
              path: /health
              port: $2
            initialDelaySeconds: 10
            periodSeconds: 15
            timeoutSeconds: 5
            failureThreshold: 5
          livenessProbe:
            tcpSocket:
              port: $2
            initialDelaySeconds: 30
            periodSeconds: 15
            timeoutSeconds: 5
            failureThreshold: 5
          volumeMounts: [{ name: tmp, mountPath: /tmp }]
      volumes: [{ name: tmp, emptyDir: {} }]
EOF
}

{ common; db users_db; sec JWT_SECRET jwt_secret; sec ADMIN_PASSWORD admin_password; val ADMIN_EMAIL admin@shop.local; } | app user-service 3001
{ common; db products_db; } | app product-service 3002
{ common; db orders_db; val PRODUCT_SERVICE_URL http://product-service:3002; } | app order-service 3003
{ common; db notifications_db; } | app notification-service 3004
{ common; sec JWT_SECRET jwt_secret
  val USER_SERVICE_URL http://user-service:3001
  val PRODUCT_SERVICE_URL http://product-service:3002
  val ORDER_SERVICE_URL http://order-service:3003
  val NOTIFICATION_SERVICE_URL http://notification-service:3004; } | app gateway 8080
echo "wrote $out"