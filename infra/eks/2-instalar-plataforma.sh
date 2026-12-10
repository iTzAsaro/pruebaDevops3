#!/usr/bin/env bash
# Instala sobre EKS: metrics-server (para el HPA), Istio, Prometheus, Kiali y CloudWatch.
source "$(dirname "$0")/config.sh"
need kubectl istioctl
aws eks update-kubeconfig --name $CLUSTER

for ADDON in metrics-server amazon-cloudwatch-observability; do
  aws eks describe-addon --cluster-name $CLUSTER --addon-name $ADDON >/dev/null 2>&1 ||
    aws eks create-addon --cluster-name $CLUSTER --addon-name $ADDON --query addon.status
done

istioctl install -y --set profile=default
VERSION=$(istioctl version --remote=false -o json | grep -oE '"version": *"[0-9.]+' | head -1 | grep -oE '[0-9]+\.[0-9]+')
for APP in prometheus kiali; do
  kubectl apply -f "https://raw.githubusercontent.com/istio/istio/release-$VERSION/samples/addons/$APP.yaml"
done

for ADDON in metrics-server amazon-cloudwatch-observability; do
  aws eks wait addon-active --cluster-name $CLUSTER --addon-name $ADDON
done
kubectl -n istio-system get pods,svc
