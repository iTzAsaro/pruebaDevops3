#!/usr/bin/env bash
# Demostración del HPA: genera carga 3 minutos. Ver en otra terminal:
#   kubectl -n vicity get hpa -w
source "$(dirname "$0")/config.sh"
need kubectl
HOST=$(kubectl -n istio-system get svc istio-ingressgateway -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
END=$((SECONDS + 180))
for _ in $(seq 40); do
  ( while [ $SECONDS -lt $END ]; do curl -s -o /dev/null "http://$HOST/api/catalog" "http://$HOST/"; done ) &
done
wait
