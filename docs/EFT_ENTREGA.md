# Evaluación Final Transversal — Guía de la entrega

## Flujo completo

```mermaid
flowchart LR
  PR[feature/* o hotfix/*] --> T[Pruebas en contenedor]
  T --> S[npm audit + Gitleaks + SonarCloud]
  S --> B[Imagen Docker + Trivy]
  B --> A[Pruebas de aceptación]
  A --> P[Docker Hub]
  P --> R{Aprobación}
  R --> E[EKS + Istio]
  E --> C[CloudWatch]
```

Si una etapa falla, las siguientes no se ejecutan. En un PR el flujo llega hasta las pruebas de aceptación; en `develop`, hasta Docker Hub; en `main`, hasta producción.

## Ramas (IE5)

| Rama | Para qué sirve | Nace de | Se integra en |
|---|---|---|---|
| `main` | Producción. Cada cambio se despliega en EKS. | — | — |
| `develop` | Integración de lo que viene. | `main` | `main` |
| `feature/<descripción>` | Una funcionalidad nueva. | `develop` | `develop` |
| `hotfix/<descripción>` | Arreglo urgente de producción. | `main` | `main` y `develop` |

## Dónde está cada requisito

| Requisito de la pauta | Archivo |
|---|---|
| Dockerfile y pruebas dentro del contenedor (IE2, IE7) | `backend/Dockerfile`, `frontend/Dockerfile` (etapa `test`) |
| Pipeline (IE4, IE6, IE9) | `.github/workflows/ci.yml` |
| SonarCloud, secretos y dependencias (IE8) | `ci.yml` (job `security-audit`), `.github/dependabot.yml` |
| Escaneo de imágenes (IE8) | `ci.yml` (job `docker-build`, Trivy) |
| Docker Hub (IE7) | `ci.yml` (job `publish`) |
| Kubernetes en AWS EKS (IE10) | `k8s/`, `infra/eks/` |
| Autoscaling (IE8) | `k8s/hpa.yaml` |
| Istio (IE12) | `k8s/istio/` |
| CloudWatch (IE12) | `infra/eks/3-cloudwatch.sh`, `infra/cloudwatch/dashboard.json` |
| Pruebas de aceptación (IE13) | `tests/acceptance/` |
| Aprobación de despliegues (IE13) | Environment `production` y Branch Protection |

## Preparar el entorno

Requiere `aws`, `kubectl`, `istioctl` y `gh`, con las credenciales del lab en `~/.aws/credentials`.

```bash
infra/eks/actualizar-secretos.sh      # en cada sesión del lab
infra/eks/1-crear-cluster.sh          # unos 15 minutos
infra/eks/2-instalar-plataforma.sh
# ... desplegar con un merge a main ...
infra/eks/3-cloudwatch.sh
infra/eks/9-eliminar-todo.sh          # al terminar: el clúster consume crédito
```

## Comandos para la demostración

```bash
kubectl -n vicity get pods,hpa,svc                      # 2 contenedores por pod: app + Istio
istioctl dashboard kiali                                # mapa de servicios
infra/eks/prueba-autoscaling.sh                         # escalar con carga
kubectl -n vicity logs deploy/vicity-backend -c backend # logs JSON
kubectl -n vicity rollout history deploy/vicity-backend # trazabilidad por commit
```

## Limitación conocida

Las órdenes se guardan en la memoria de cada pod. Istio mantiene a cada cliente en la misma réplica mediante una cookie, pero los datos se pierden si el pod se reinicia. La solución definitiva es una base de datos.

## Uso de inteligencia artificial

Se usó Claude Code (Anthropic) para revisar el repositorio contra la pauta y para generar la configuración de esta entrega: `ci.yml`, Dockerfiles, manifiestos de `k8s/`, scripts de `infra/`, pruebas de aceptación y este documento. El equipo debe revisar y validar ese contenido. https://bibliotecas.duoc.cl/ia

## Pendiente del equipo (sin IA)

- [ ] Por qué elegimos GitFlow frente a GitHub Flow y trunk-based (IE1, IE2)
- [ ] Justificación de las decisiones técnicas
- [ ] Reflexión individual de Alexsander Rosales
- [ ] Reflexión individual de Kevin
- [ ] Reflexión individual de Paulo Rivas
