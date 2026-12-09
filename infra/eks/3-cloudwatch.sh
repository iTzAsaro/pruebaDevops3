#!/usr/bin/env bash
# Crea el dashboard y las alarmas de CloudWatch. Ejecutar después del primer despliegue.
source "$(dirname "$0")/config.sh"
LOGS=/aws/containerinsights/$CLUSTER/application

aws logs create-log-group --log-group-name $LOGS 2>/dev/null || true
aws logs put-metric-filter --log-group-name $LOGS --filter-name vicity-5xx \
  --filter-pattern '{ $.log_processed.statusCode >= 500 }' \
  --metric-transformations metricName=Errors5xx,metricNamespace=Vicity/App,metricValue=1,defaultValue=0

aws cloudwatch put-dashboard --dashboard-name Vicity-EFT --dashboard-body file://infra/cloudwatch/dashboard.json

# alarma NOMBRE ESPACIO MÉTRICA ESTADÍSTICA UMBRAL [dimensiones...]
alarma() {
  local name=$1 ns=$2 metric=$3 stat=$4 limit=$5; shift 5
  aws cloudwatch put-metric-alarm --alarm-name "$name" --namespace "$ns" --metric-name "$metric" \
    --statistic "$stat" --threshold "$limit" --comparison-operator GreaterThanThreshold \
    --period 60 --evaluation-periods 3 --treat-missing-data notBreaching ${1:+--dimensions "$@"}
}
alarma vicity-cpu-nodos-alta ContainerInsights node_cpu_utilization Average 80 Name=ClusterName,Value=$CLUSTER
alarma vicity-memoria-nodos-alta ContainerInsights node_memory_utilization Average 80 Name=ClusterName,Value=$CLUSTER
alarma vicity-errores-5xx Vicity/App Errors5xx Sum 5
echo "https://$AWS_DEFAULT_REGION.console.aws.amazon.com/cloudwatch/home#dashboards:name=Vicity-EFT"
