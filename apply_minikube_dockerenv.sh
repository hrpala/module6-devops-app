#!/bin/bash

set -e

echo "=== STARTING MINIKUBE DEPLOYMENT ==="
date

echo "=== CHECKING TOOLS ==="
command -v minikube >/dev/null || { echo "minikube missing"; exit 1; }
command -v kubectl >/dev/null || { echo "kubectl missing"; exit 1; }
command -v docker >/dev/null || { echo "docker missing"; exit 1; }

echo "=== STARTING MINIKUBE ==="
minikube start --driver=docker

echo "=== USING MINIKUBE DOCKER ENV ==="
eval $(minikube -p minikube docker-env)

echo "=== BUILDING LOCAL IMAGES ==="
docker build -t module5-backend:latest ./banking-backend
docker build -t module5-studentportfolio:latest ./studentportfolio

echo "=== VERIFYING IMAGES ==="
docker images | grep -E 'module5-backend|module5-studentportfolio' || true

echo "=== APPLYING K8S MANIFESTS ==="
kubectl apply -f k8s/

echo "=== RESTARTING DEPLOYMENTS ==="
kubectl rollout restart deployment backend || true
kubectl rollout restart deployment studentportfolio || true
kubectl rollout restart deployment transactions || true
kubectl rollout restart deployment nginx || true

echo "=== WAITING FOR DEPLOYMENTS ==="
kubectl rollout status deployment/backend
kubectl rollout status deployment/studentportfolio
kubectl rollout status deployment/transactions
kubectl rollout status deployment/nginx

echo "=== PODS ==="
kubectl get pods -o wide

echo "=== SERVICES ==="
kubectl get svc

echo "=== DONE ==="
echo "Run: minikube service nginx"
date