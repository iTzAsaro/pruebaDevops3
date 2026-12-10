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

## Por qué elegimos GitFlow (IE1, IE2)

Elegimos **GitFlow** (`main`, `develop`, `feature/*`, `hotfix/*`) porque el pipeline (`ci.yml`) separa la integración (`develop`, que publica `:develop` en Docker Hub sin tocar el clúster) de producción (`main`, que despliega en AWS EKS tras aprobación manual). **GitHub Flow** no nos sirve aquí porque solo usa `main` y no ofrece una rama intermedia para publicar e integrar cambios antes de producción; **Trunk-Based Development** tampoco encaja porque requiere commits continuos sobre `main` respaldados por *feature flags* que la aplicación no tiene. En cambio, GitFlow nos permitió integrar de forma secuencial `feature/docker-pruebas`, `feature/eks-istio` y `feature/pipeline-eft` en `develop`, y aislar `hotfix/cross-spawn-cve` directo desde `main` hacia `main` y `develop` sin mezclar trabajo en curso.

## Justificación de las decisiones técnicas

- **AWS EKS (`infra/eks/`, `k8s/`):** Elegimos EKS para operar la aplicación en un clúster Kubernetes administrado en dos zonas de disponibilidad con `HPA` (`ContainerResource`), `PDB` y rolling updates sin caída. Combinado con Kustomize en `ci.yml`, cada despliegue queda etiquetado con el SHA del commit y deja configurado `rollout undo` en caso de que falle la verificación posterior.
- **Istio (`k8s/istio/`):** Incorporamos Istio para exigir mTLS `STRICT` entre pods, restringir el acceso al backend mediante `AuthorizationPolicy` y exponer la entrada pública por HTTPS con TLS 1.2+ (tras el bloqueo de SonarCloud por la regla S5332). También resuelve la afinidad por cookie (`vicity-affinity`) requerida mientras las órdenes vivan en memoria.
- **SonarCloud (`sonar-project.properties`, `ci.yml`):** Lo integramos con `sonar.qualitygate.wait=true` dentro de `security-audit` para bloquear automáticamente cualquier PR o merge ante vulnerabilidades, bugs o reglas de seguridad en el código (como ocurrió con S5332). Complementa a `npm audit` (dependencias), Gitleaks junto a reglas propias (secretos) y Trivy (imágenes) antes de publicar o desplegar.

## Reflexiones individuales

### Alexsander Rosales
En esta entrega me tocó armar y conectar el flujo completo desde las pruebas unitarias dentro de los Dockerfiles hasta el despliegue en AWS EKS con Istio y CloudWatch. Cuando SonarCloud bloqueó el pipeline por la regla S5332 en el `Gateway` y en la prueba de carga, entendí en la práctica que las compuertas sirven para corregir el diseño de raíz (cifrando por mTLS y HTTPS) en vez de desactivar alertas. También comprobé la utilidad de GitFlow al aislar `hotfix/cross-spawn-cve` desde `main`, y dejé configurada la aprobación manual en `production` junto a pruebas de aceptación sobre HTTPS y rollback automático como resguardo ante eventuales fallos de despliegue.

### Kevin Gallardo
En mis commits (`feature/kevin-observability`, PR #9) me tocó implementar la instrumentación de `/metrics` con `prom-client`, los logs estructurados en JSON en backend y frontend, el stack local de Prometheus/Grafana (`docker-compose.monitoring.yml`) y los scripts de recolección en `scripts/ie3/` junto a `ie3-metrics.yml`. Aunque en esa etapa dejé las validaciones en pruebas unitarias y `promtool` por falta de daemon Docker activo, estandarizar esos logs JSON y `/metrics` permitió que luego el despliegue en EKS los reutilizara directamente para alertas `Errors5xx` en CloudWatch y el scraping de la malla sin cambiar el código de negocio.

### Paulo Rivas
En mis commits (`feat/k8s-aws-ie2-paulo`, PR #8, y las pruebas de flujo en los PRs #13 al #16) trabajé en la base de manifiestos de Kubernetes (`k8s/`), el despliegue inicial en AWS EC2 con probes y límites de recursos (`docs/EVIDENCIAS_IE2_PAULO_RIVAS.md`), y en comprobar en vivo los bloqueos de secretos del pipeline al introducir y luego retirar claves de prueba en `server.js`. Esa experiencia me mostró la diferencia entre levantar manifiestos básicos en una instancia y migrar hacia un clúster EKS administrado con Kustomize, `HPA`, `PDB` e Istio mTLS como quedó en la entrega final.

## Uso de inteligencia artificial

Se usó Claude Code (Anthropic) y Antigravity CLI para revisar el repositorio contra la pauta y generar/actualizar configuraciones y documentación de esta entrega (`ci.yml`, Dockerfiles, manifiestos de `k8s/`, scripts de `infra/`, pruebas de aceptación, `README.md` y este documento). El equipo debe revisar y validar ese contenido conforme a https://bibliotecas.duoc.cl/ia.
