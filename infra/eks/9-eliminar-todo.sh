#!/usr/bin/env bash
# Borra el clúster para no gastar el crédito del lab. NO se puede deshacer.
source "$(dirname "$0")/config.sh"
need kubectl
read -rp "Se eliminará $CLUSTER de la cuenta $ACCOUNT. Escribe el nombre para confirmar: " OK
[[ "$OK" == "$CLUSTER" ]] || exit 1
aws eks update-kubeconfig --name $CLUSTER
# Primero el Load Balancer: si no, queda huérfano y sigue cobrando.
kubectl -n istio-system delete svc istio-ingressgateway --ignore-not-found --wait
aws eks delete-nodegroup --cluster-name $CLUSTER --nodegroup-name $NODEGROUP --query nodegroup.status
aws eks wait nodegroup-deleted --cluster-name $CLUSTER --nodegroup-name $NODEGROUP
aws eks delete-cluster --name $CLUSTER --query cluster.status
