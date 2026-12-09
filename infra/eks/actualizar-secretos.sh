#!/usr/bin/env bash
# Copia las credenciales AWS locales a GitHub Secrets.
# El lab las renueva en cada sesión: ejecutar cada vez que se inicia.
source "$(dirname "$0")/config.sh"
need gh
for KEY in aws_access_key_id aws_secret_access_key aws_session_token; do
  aws configure get $KEY | tr -d '\n' | gh secret set "${KEY^^}" -R $REPO
done
