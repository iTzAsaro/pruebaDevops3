# Valores comunes de los scripts. Se carga con "source".
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
export AWS_DEFAULT_REGION=us-east-1 AWS_PAGER=""
CLUSTER=vicity-eks
NODEGROUP=vicity-nodes
REPO=iTzAsaro/pruebaDevops3
command -v aws >/dev/null || { echo "Falta instalar: aws"; exit 1; }
ACCOUNT=$(aws sts get-caller-identity --query Account --output text) || {
  echo "Credenciales AWS vencidas: copia las nuevas del lab a ~/.aws/credentials"; exit 1; }
LAB_ROLE="arn:aws:iam::$ACCOUNT:role/LabRole"
need() { for c in "$@"; do command -v "$c" >/dev/null || { echo "Falta instalar: $c"; exit 1; }; done; }
