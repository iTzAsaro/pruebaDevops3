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

Usamos **GitFlow** (`main`, `develop`, `feature/*`, `hotfix/*`), detallado en [CONTRIBUTING.md](../CONTRIBUTING.md), en lugar de **GitHub Flow** o **Trunk-Based Development**:

| Criterio | GitFlow (elegido) | GitHub Flow | Trunk-Based Development |
|---|---|---|---|
| **Separación de ambientes** | `develop` publica `:develop` en Docker Hub; `main` despliega a AWS EKS con aprobación. | Solo existe `main`; cada merge apunta directo a producción. | Commits constantes a `main` apoyados en *feature flags*. |
| **Trabajo en paralelo** | Varias ramas `feature/*` se integran primero en `develop` antes de pasar a producción. | Ramas cortas directo contra `main`, sin etapa intermedia de integración. | Exige integración diaria y flags en el código para ocultar cambios incompletos. |
| **Arreglos urgentes** | `hotfix/*` sale directo de `main` (como `hotfix/cross-spawn-cve`) y vuelve a `main` y `develop`. | Comparte el flujo normal sobre `main`. | Se corrige sobre el trunk o revirtiendo commits. |

Elegimos GitFlow por tres razones prácticas del proyecto:
1. **Encaja con las etapas de `ci.yml`:** en un PR solo se valida hasta pruebas de aceptación; en `develop` se publica el canal `:develop` en Docker Hub sin tocar el clúster; y solo `main` despliega en EKS tras aprobación manual.
2. **Permitió aislar un hotfix real:** cuando hubo que actualizar `cross-spawn` a `7.1.2` por una vulnerabilidad crítica (`hotfix/cross-spawn-cve`), pudimos partir desde `main` sin arrastrar cambios que estaban en desarrollo.
3. **Costo asumido:** requiere mantener sincronizadas `develop` y `main`; lo mitigamos usando ramas `feature/*` cortas y acotadas (`feature/docker-pruebas`, `feature/eks-istio`, `feature/pipeline-eft`).

## Justificación de las decisiones técnicas

- **Pruebas dentro del contenedor (`backend/Dockerfile`, `frontend/Dockerfile`):** agregamos una etapa `test` con `node:24-alpine` para correr `npm run test:coverage` dentro del mismo entorno donde se ejecuta la app, extrayendo los `lcov.info` con `docker cp`. Así evitamos diferencias entre el runner de CI y el contenedor real.
- **Node 24 y sin `npm` en producción:** en la etapa `production` corremos con `USER node` y eliminamos `npm` y `npx`, porque no se necesitan en ejecución y sus paquetes internos generaban alertas `HIGH`/`CRITICAL` en Trivy.
- **Compuertas en cascada (`ci.yml`):** `unit-tests` -> `security-audit` (`npm audit --audit-level=high`, Gitleaks `v8.30.1`, reglas propias de secretos y SonarCloud con `sonar.qualitygate.wait=true`) -> `docker-build` (check de usuario no-root y Trivy `v0.77.0`) -> `acceptance` -> `publish` -> `production`. Si una etapa falla, el flujo se corta antes de publicar o desplegar.
- **Artefacto único y pruebas de aceptación antes de Docker Hub:** la imagen validada en `docker-build` se exporta como artefacto con el tag `${github.sha}`, se levanta con `docker compose up -d --no-build --wait` y pasa `tests/acceptance/acceptance.test.mjs` antes del push a Docker Hub. Lo que llega al clúster es exactamente lo que se probó.
- **AWS EKS + Kustomize (`k8s/`, `infra/eks/`):** Kustomize reemplaza el tag por el SHA del commit en cada deploy y guarda `kubernetes.io/change-cause`, lo que permite ejecutar `kubectl rollout undo` de forma automática si falla la verificación en producción.
- **Istio Service Mesh (`k8s/istio/`):** se activó mTLS `STRICT` (`PeerAuthentication`) y `AuthorizationPolicy` para que solo el frontend y el ingress gateway llamen al backend; el `Gateway` redirige HTTP a HTTPS con TLS 1.2+ (ajuste aplicado tras el bloqueo de SonarCloud por la regla S5332); el `VirtualService` limita los reintentos a `connect-failure,refused-stream` para no duplicar `POST`; y el `DestinationRule` usa afinidad por cookie (`vicity-affinity`) mientras las órdenes sigan en memoria.
- **Escalamiento y resiliencia (`k8s/hpa.yaml`, `k8s/pdb.yaml`):** el HPA (`minReplicas: 2`, `maxReplicas: 5`) mide CPU sobre `ContainerResource` al 60% para ignorar el consumo del sidecar de Istio, acompañado de `PodDisruptionBudget` (`minAvailable: 1`), `RollingUpdate` con `maxUnavailable: 0` y `readOnlyRootFilesystem: true`.
- **Observabilidad con CloudWatch, Prometheus y Kiali (`infra/eks/3-cloudwatch.sh`, `infra/cloudwatch/dashboard.json`):** el add-on de CloudWatch recoge logs JSON de aplicación y genera métricas `Errors5xx` y alarmas de CPU/memoria, mientras `ci.yml` envía `PipelineDuration`, `Deployments` y `TestCoverage` al namespace `Vicity/CICD`.
- **Aprobación manual y persistencia en memoria:** el Environment `production` exige aprobación humana antes de aplicar cambios en EKS. Mantener las órdenes en memoria se dejó documentado como limitación conocida para priorizar el pipeline, la malla y el monitoreo dentro del tiempo y presupuesto del lab.

## Reflexiones individuales

### Alexsander Rosales — Tech Lead, CI/CD, Seguridad y Cloud EFT
En esta entrega final me tocó armar y conectar la parte más exigente del flujo: llevar las pruebas unitarias dentro de los Dockerfiles, encadenar las compuertas de seguridad en `ci.yml` y migrar el despliegue hacia AWS EKS con Istio y CloudWatch. Ver cómo SonarCloud bloqueó el pipeline por la regla S5332 (primero en el script de prueba de carga y luego en el Gateway sin TLS) me dejó claro que las reglas automáticas sirven cuando obligan a corregir el diseño en vez de desactivar la alerta: terminar pasando el tráfico interno por mTLS y la entrada pública por HTTPS mejoró el resultado real.

También me sirvió manejar el flujo completo con GitFlow en un caso concreto con `hotfix/cross-spawn-cve` y configurar el rollback automático más la aprobación manual en el entorno `production`. Coordinar lo que ya habían avanzado Paulo en Kubernetes base y Kevin en métricas permitió cerrar el pipeline de punta a punta sin romper los contratos de `/api/health` y `/metrics`.

### Kevin Gallardo — Observabilidad y Métricas
El trabajo que levantamos en la etapa anterior con los endpoints `/metrics` en Prometheus, los logs estructurados en JSON y los scripts de recolección de cobertura fue la base para que en la entrega final el servicio pudiera monitorearse en un clúster real. Al revisar cómo se integró en EKS, ver que los mismos logs JSON alimentan el filtro métrico de `Errors5xx` en CloudWatch y que la cobertura LCOV extraída desde el contenedor se publica directo hacia `Vicity/CICD` muestra el sentido práctico de estandarizar la telemetría desde la aplicación.

También aprendí la diferencia entre mirar métricas en un entorno local con Docker Compose y hacerlo detrás de un service mesh como Istio, donde cada pod lleva un sidecar adicional y el HPA debe medir específicamente el contenedor de la aplicación para no escalar por ruido del proxy.

### Paulo Rivas — Base Kubernetes e Infraestructura AWS
Cuando partimos en la etapa previa armando los primeros manifiestos de Kubernetes y levantando las pruebas iniciales en AWS, el foco era lograr que backend y frontend corrieran con probes y servicios separados. Ver cómo esa estructura base evolucionó en la entrega final hacia EKS administrado con Kustomize, `PodDisruptionBudget`, `HorizontalPodAutoscaler` e Istio con mTLS y afinidad por cookie me ayudó a entender qué falta entre un despliegue que simplemente funciona y uno preparado para producción.

Además, revisar los PR de pruebas de auditoría y ver cómo el pipeline termina etiquetando cada imagen con su commit SHA y revirtiendo automáticamente si la prueba de aceptación sobre HTTPS falla refuerza la importancia de mantener los manifiestos declarativos y reproducibles desde el inicio.

## Uso de inteligencia artificial

Se usó Claude Code (Anthropic) y Antigravity CLI para revisar el repositorio contra la pauta y generar/actualizar configuraciones y documentación de esta entrega (`ci.yml`, Dockerfiles, manifiestos de `k8s/`, scripts de `infra/`, pruebas de aceptación, `README.md` y este documento). El equipo debe revisar y validar ese contenido conforme a https://bibliotecas.duoc.cl/ia.
