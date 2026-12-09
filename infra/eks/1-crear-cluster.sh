#!/usr/bin/env bash
# Crea el clúster EKS y sus nodos. Tarda unos 15 minutos. Se puede repetir sin problema.
source "$(dirname "$0")/config.sh"
need kubectl

# Dos zonas de disponibilidad de la VPC por defecto.
VPC=$(aws ec2 describe-vpcs --filters Name=is-default,Values=true --query 'Vpcs[0].VpcId' --output text)
read -r -a SUBNETS <<< "$(aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=$VPC" "Name=availability-zone,Values=us-east-1a,us-east-1b" \
  --query 'Subnets[].SubnetId' --output text)"
# Etiqueta que usa EKS para ubicar el Load Balancer público.
aws ec2 create-tags --resources "${SUBNETS[@]}" --tags Key=kubernetes.io/role/elb,Value=1

if ! aws eks describe-cluster --name $CLUSTER >/dev/null 2>&1; then
  ROLE=$(aws iam list-roles --query "Roles[?contains(RoleName,'LabEksClusterRole')].Arn | [0]" --output text)
  aws eks create-cluster --name $CLUSTER --role-arn "$ROLE" --kubernetes-version 1.36 \
    --resources-vpc-config "subnetIds=$(IFS=,; echo "${SUBNETS[*]}"),endpointPublicAccess=true" \
    --access-config authenticationMode=API_AND_CONFIG_MAP,bootstrapClusterCreatorAdminPermissions=true \
    --query cluster.status
fi
echo "Esperando al clúster..."; aws eks wait cluster-active --name $CLUSTER

if ! aws eks describe-nodegroup --cluster-name $CLUSTER --nodegroup-name $NODEGROUP >/dev/null 2>&1; then
  # LabRole: el rol de nodos del lab no tiene permisos de CloudWatch.
  aws eks create-nodegroup --cluster-name $CLUSTER --nodegroup-name $NODEGROUP \
    --node-role "$LAB_ROLE" --subnets "${SUBNETS[@]}" --instance-types t3.large \
    --scaling-config minSize=2,maxSize=3,desiredSize=2 --query nodegroup.status
fi
echo "Esperando a los nodos..."; aws eks wait nodegroup-active --cluster-name $CLUSTER --nodegroup-name $NODEGROUP
aws eks update-kubeconfig --name $CLUSTER
kubectl get nodes
