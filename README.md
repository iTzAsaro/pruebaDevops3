# Microservicio DevOps (Vicity) — Evaluación Final Transversal (EFT)

> **Asignatura:** DOY0101 - Ingeniería DevOps  
> **Institución:** Duoc UC  
> **Evaluación:** Evaluación Final Transversal (EFT)  
> **Estado:** 🟢 Implementado — Pipeline CI/CD en GitHub Actions, Docker Hub, AWS EKS + Istio y CloudWatch  
> **Guía de entrega EFT:** [docs/EFT_ENTREGA.md](docs/EFT_ENTREGA.md)  
> **Histórico y checklist EP3:** [docs/CHECKLIST_EP3.md](docs/CHECKLIST_EP3.md)

[![CI/CD Pipeline](https://github.com/iTzAsaro/pruebaDevops3/actions/workflows/ci.yml/badge.svg)](https://github.com/iTzAsaro/pruebaDevops3/actions/workflows/ci.yml)
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=iTzAsaro_pruebaDevops3&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=iTzAsaro_pruebaDevops3)
[![Security Rating](https://sonarcloud.io/api/project_badges/measure?project=iTzAsaro_pruebaDevops3&metric=security_rating)](https://sonarcloud.io/summary/new_code?id=iTzAsaro_pruebaDevops3)
[![Vulnerabilities](https://sonarcloud.io/api/project_badges/measure?project=iTzAsaro_pruebaDevops3&metric=vulnerabilities)](https://sonarcloud.io/summary/new_code?id=iTzAsaro_pruebaDevops3)

---

## 👥 Equipo de Trabajo y Roles

| Integrante | Rol en el Proyecto | Aporte Verificable en el Repositorio (EFT y Base EP3) | Área Principal |
| :--- | :--- | :--- | :--- |
| **Paulo Rivas** | **Cloud & Infrastructure Engineer** | Manifiestos base de Kubernetes y evidencias iniciales en AWS (`k8s/` base EP3, [`docs/EVIDENCIAS_IE2_PAULO_RIVAS.md`](docs/EVIDENCIAS_IE2_PAULO_RIVAS.md)) y pruebas de auditoría/flujo en PRs. | **K8s Base & Evidencias AWS (EP3)** |
| **Kevin Gallardo** | **Observability & Dashboards Engineer** | Instrumentación Prometheus (`/metrics`), logs JSON, stack local Prometheus/Grafana y métricas CI ([`observability/`](observability/), [`scripts/ie3/`](scripts/ie3/), `docs/KEVIN_*.md` en EP3). | **Métricas, Logging & Dashboards (EP3)** |
| **Alexsander Rosales** | **Tech Lead, CI/CD, Security & Cloud EFT** | GitFlow, pipeline completo en `.github/workflows/ci.yml`, pruebas en contenedor y aceptación, SonarCloud/Gitleaks/Trivy, despliegue en AWS EKS + Istio + CloudWatch (`infra/eks/`, `k8s/istio/`, `hpa.yaml`, `pdb.yaml`) y guía EFT. | **CI/CD, Seguridad, EKS/Istio & CloudWatch** |

---

## 🎯 Propósito del Proyecto (Evaluación Final Transversal)

La **Evaluación Final Transversal (EFT)** consolida el ciclo completo de Ingeniería DevOps sobre la plataforma de preventas **Vicity** (microservicios `backend` y `frontend` en Node.js), integrando desarrollo controlado, seguridad automatizada, entrega continua inmutable y observabilidad en producción sobre AWS:

1. **Control de Versiones con GitFlow y Gobernanza:** Uso de ramas `main`, `develop`, `feature/*` y `hotfix/*` ([CONTRIBUTING.md](CONTRIBUTING.md)) protegidas por Pull Requests y checks obligatorios ([`.github/branch-protection-rules.json`](.github/branch-protection-rules.json)).
2. **Pruebas y Cobertura Dentro del Contenedor:** Etapa `test` dedicada en `backend/Dockerfile` y `frontend/Dockerfile` sobre `node:24-alpine`, extrayendo reportes LCOV sin contaminar la imagen final de producción.
3. **Seguridad *Shift-Left* y Compuertas *Fail-Safe*:** Auditoría de dependencias (`npm audit --audit-level=high`, Dependabot), detección de secretos (Gitleaks + reglas en CI), SAST bloqueante en SonarCloud (`sonar.qualitygate.wait=true`) y escaneo de imágenes con Trivy (`HIGH`/`CRITICAL`).
4. **Pruebas de Aceptación e Inmutabilidad:** Validación automática E2E con `docker-compose.yml` y [`tests/acceptance/acceptance.test.mjs`](tests/acceptance/acceptance.test.mjs) antes de publicar las imágenes etiquetadas con el SHA del commit en Docker Hub.
5. **Despliegue Orquestado en AWS EKS con Istio:** Despliegue con Kustomize, mTLS `STRICT`, `AuthorizationPolicy`, exposición HTTPS en `Gateway`, `HorizontalPodAutoscaler` (`ContainerResource`), `PodDisruptionBudget` y rollback automático si falla la verificación en vivo.
6. **Observabilidad Unificada:** Métricas en `/metrics`, logs JSON, Prometheus + Kiali en Istio, stack local con Grafana y monitoreo productivo en AWS CloudWatch (`Vicity-EFT`, alarmas y métricas `Vicity/CICD`).

---

## 📚 Índice Maestro de Documentación

| Documento | Alcance | Responsable | Descripción |
| :--- | :---: | :---: | :--- |
| [**`docs/EFT_ENTREGA.md`**](docs/EFT_ENTREGA.md) | **EFT (Principal)** | Equipo | Guía de entrega EFT: flujo completo, GitFlow, decisiones técnicas, comandos EKS/Istio y reflexiones. |
| [**`CONTRIBUTING.md`**](CONTRIBUTING.md) | **EFT / General** | Equipo | Estándar GitFlow, Conventional Commits y proceso de Pull Requests. |
| [**`docs/CHECKLIST_EP3.md`**](docs/CHECKLIST_EP3.md) | **Base EP3** | Equipo | Matriz histórica de cumplimiento y verificación de la Evaluación Parcial 3. |
| [**`docs/TOMA_DE_DECISIONES.md`**](docs/TOMA_DE_DECISIONES.md) | **Base EP3 (IE4)** | Alexsander | Informe técnico de decisiones basadas en métricas y declaración ética de IA. |
| [**`docs/POLITICAS_CUMPLIMIENTO_Y_AUDITORIA_IE5.md`**](docs/POLITICAS_CUMPLIMIENTO_Y_AUDITORIA_IE5.md) | **Base EP3 (IE5)** | Alexsander | Arquitectura de Branch Protection, escaneo SAST y SonarCloud Quality Gate. |
| [**`docs/PROTOCOLO_PRUEBA_FAIL_SAFE_IE6.md`**](docs/PROTOCOLO_PRUEBA_FAIL_SAFE_IE6.md) | **Base EP3 (IE6)** | Alexsander | Protocolo de PoC de corte de pipeline ante falla crítica y recuperación en PR #7. |
| [**`docs/EVIDENCIAS_IE2_PAULO_RIVAS.md`**](docs/EVIDENCIAS_IE2_PAULO_RIVAS.md) | **Base EP3 (IE2)** | Paulo | Evidencias previas de infraestructura AWS y Kubernetes. |
| [**`docs/KEVIN_ENTREGA_EP3.md`**](docs/KEVIN_ENTREGA_EP3.md) | **Base EP3 (IE1/IE3)** | Kevin | Resumen de entrega del módulo de observabilidad, endpoints y dashboards. |
| [**`docs/KEVIN_DASHBOARD_IE3.md`**](docs/KEVIN_DASHBOARD_IE3.md) | **Base EP3 (IE3)** | Kevin | Especificación de los 4 paneles de Grafana y consultas PromQL. |
| [**`docs/KEVIN_METRICAS.md`**](docs/KEVIN_METRICAS.md) | **Base EP3 (IE1)** | Kevin | Catálogo de métricas HTTP, heap y disponibilidad en `/metrics`. |
| [**`docs/KEVIN_STACK_MONITOREO.md`**](docs/KEVIN_STACK_MONITOREO.md) | **Base EP3 (IE1)** | Kevin | Configuración del stack Prometheus, Grafana y Blackbox Exporter. |
| [**`docs/KEVIN_LOGGING.md`**](docs/KEVIN_LOGGING.md) | **Base EP3 (IE1)** | Kevin | Pipeline de recolección y formato JSON de logs estructurados. |
| [**`docs/evidencias/`**](docs/evidencias/) | **Base EP3** | Alexsander | Capturas de respaldo de etapas previas de evaluación. |

---

## 🏗️ Arquitectura del Pipeline CI/CD & Observabilidad

```mermaid
flowchart TD
    subgraph Trigger ["Disparadores GitFlow"]
        PR["Pull Request a main / develop"] --> Stage1
        PushDev["Push a develop"] --> Stage1
        PushMain["Push a main"] --> Stage1
    end

    subgraph Pipeline ["GitHub Actions CI/CD Pipeline (.github/workflows/ci.yml)"]
        subgraph Stage1 ["1. Pruebas en Contenedor (unit-tests)"]
            T1["docker build --target test (backend & frontend)"]
            T2["npm run test:coverage (LCOV extraído con docker cp)"]
            T1 --> T2
        end

        subgraph Stage2 ["2. Seguridad, Secretos & Calidad (security-audit)"]
            SCA["npm audit --audit-level=high"]
            Sec["Gitleaks v8.30.1 + reglas propias"]
            Sonar["SonarCloud SAST (sonar.qualitygate.wait=true)"]
            SCA --> Sec --> Sonar
        end

        subgraph Stage3 ["3. Imágenes & Trivy (docker-build)"]
            Build["Build producción (node:24-alpine, USER node, sin npm)"]
            Trivy["Trivy v0.77.0 (bloquea HIGH y CRITICAL)"]
            Build --> Trivy
        end

        subgraph Stage4 ["4. Entorno Simulado (acceptance)"]
            Compose["docker compose up -d --no-build --wait"]
            Acc["node --test tests/acceptance/*.test.mjs"]
            Compose --> Acc
        end

        subgraph Stage5 ["5. Registro (publish — solo push)"]
            Hub["Docker Hub: SHA + develop / latest"]
        end

        subgraph Stage6 ["6. Producción (production — solo main + aprobación)"]
            Gate{"Aprobación manual\nEnvironment: production"}
            EKS["Kustomize + AWS EKS + Istio (mTLS & HTTPS)"]
            Verify["Pruebas aceptación HTTPS\n(rollout undo si falla)"]
            CW["Métricas Vicity/CICD -> CloudWatch"]
            Gate --> EKS --> Verify --> CW
        end

        Stage1 --> Stage2 --> Stage3 --> Stage4 --> Stage5 --> Stage6
    end
```

---

## 📂 Estructura del Repositorio

```text
├── .github/
│   ├── branch-protection-rules.json  # Reglas de Branch Protection (IE5)
│   ├── dependabot.yml                # Escaneo programado de dependencias npm y actions
│   └── workflows/
│       ├── ci.yml                    # Pipeline CI/CD EFT (Test en contenedor, SAST, Trivy, Compose, Docker Hub, EKS)
│       └── ie3-metrics.yml           # Recolección automatizada de métricas de build y cobertura
├── .gitleaks.toml                    # Configuración de detección de secretos
├── .sonarcloud.properties            # Exclusiones de SonarCloud Automatic Analysis
├── sonar-project.properties          # Configuración de SonarCloud / SonarScanner CI
├── CONTRIBUTING.md                   # Estrategia GitFlow, Conventional Commits y flujo de PR
├── docker-compose.yml                # Stack multi-contenedor de producción (Backend + Frontend)
├── docker-compose.dev.yml            # Overlay de desarrollo local con recarga en vivo
├── docker-compose.monitoring.yml     # Stack de observabilidad (Prometheus + Grafana + Blackbox)
├── docs/
│   ├── EFT_ENTREGA.md                # Guía principal EFT, GitFlow, decisiones técnicas y reflexiones
│   ├── CHECKLIST_EP3.md              # Matriz histórica de verificación EP3
│   ├── TOMA_DE_DECISIONES.md         # Informe técnico de decisiones basadas en métricas (EP3)
│   ├── POLITICAS_CUMPLIMIENTO_Y_AUDITORIA_IE5.md
│   ├── PROTOCOLO_PRUEBA_FAIL_SAFE_IE6.md
│   ├── EVIDENCIAS_IE2_PAULO_RIVAS.md
│   ├── KEVIN_*.md                    # Documentación de observabilidad, métricas y logging
│   └── evidencias/                   # Capturas de respaldo
├── backend/                          # Microservicio Backend REST MVC (Node.js)
│   ├── src/                          # Controladores, middleware, observabilidad (/metrics), router y server
│   ├── tests/                        # Pruebas unitarias de endpoints, negocio y observabilidad
│   ├── Dockerfile                    # Multi-stage (builder, test, production sin npm y USER node)
│   └── package.json
├── frontend/                         # Cliente Web SPA y Servidor Gateway (Node.js)
│   ├── public/                       # Shell HTML e iconos
│   ├── src/                          # Componentes, vistas SPA, catálogo y store
│   ├── observability/                # Métricas (/metrics), logger y trace propagation
│   ├── tests/                        # Pruebas unitarias de componentes, gateway y métricas
│   ├── Dockerfile                    # Multi-stage (builder, test, production sin npm y USER node)
│   └── package.json
├── infra/
│   ├── eks/                          # Scripts de aprovisionamiento EKS, Istio, CloudWatch y carga
│   └── cloudwatch/dashboard.json     # Dashboard CloudWatch Vicity-EFT
├── k8s/                              # Manifiestos Kubernetes (base EP3 por Paulo Rivas; EKS/Istio/HPA/PDB EFT por Alexsander Rosales)
│   ├── namespace.yaml                # Namespace aislado vicity
│   ├── backend-deployment.yaml       # Deployment Backend endurecido con probes y spread
│   ├── backend-service.yaml          # ClusterIP backend (puerto 3000)
│   ├── frontend-deployment.yaml      # Deployment Frontend endurecido con probes y spread
│   ├── frontend-service.yaml         # ClusterIP frontend (puerto 80)
│   ├── hpa.yaml                      # HorizontalPodAutoscaler (ContainerResource CPU 60%)
│   ├── pdb.yaml                      # PodDisruptionBudget (minAvailable: 1)
│   ├── istio/                        # Gateway HTTPS, VirtualService, DestinationRule y mTLS STRICT
│   └── kustomization.yaml            # Gestión declarativa e inyección de tags SHA
├── observability/                    # Stack local de observabilidad (base EP3 por Kevin Gallardo)
│   ├── prometheus/                   # Configuración y reglas de alertas PromQL
│   ├── grafana/                      # Dashboards aprovisionados
│   ├── logging/                      # Pipeline de recolección FluentBit
│   ├── blackbox/                     # Configuración de probes HTTP Blackbox Exporter
│   └── kubernetes/                   # ServiceMonitors y scrape configs
├── scripts/ie3/                      # Scripts de validación PromQL y extracción LCOV
└── tests/acceptance/                 # Pruebas E2E de aceptación sobre entorno desplegado
```

---

## ⚙️ Ejecución y Pruebas Locales

### Requisitos Previos
* [Node.js](https://nodejs.org/) v24+ (usado en `Dockerfiles` y CI; compatible con v20+ localmente).
* [Docker](https://www.docker.com/) y Docker Compose instalados.
* [Git](https://git-scm.com/) configurado localmente.

### 1. Ejecución de Pruebas Unitarias
Ambas suites utilizan el motor nativo de pruebas de Node.js (`node --test`), ejecutándose sin dependencias externas complejas (28 pruebas automatizadas en total):
```bash
# Probar el microservicio Backend (12 pruebas: endpoints + observabilidad)
cd backend
npm test

# Probar la interfaz Frontend (16 pruebas: componentes SPA + gateway estático + métricas)
cd ../frontend
npm test
```

### 2. Cobertura de pruebas y pruebas de aceptación

Cada módulo conserva `npm test` y expone `npm run test:coverage`, que genera salida legible y LCOV mediante `c8`:

```bash
cd backend && npm run test:coverage
cd ../frontend && npm run test:coverage
```

Los reportes quedan en `backend/coverage/lcov.info` y `frontend/coverage/lcov.info`. `coverage/` está excluido de Git y Docker.

### 3. Levantamiento con Docker Compose (Orquestación Local)

#### 3.1 Modo producción (imágenes inmutables)

Construye las imágenes desde los `Dockerfile` y levanta el stack en una red aislada con healthchecks activos:

```bash
docker compose up --build -d
```

* **Frontend:** Disponible en `http://localhost:5000`
* **Backend API:** Disponible en `http://localhost:3000/api`
* **Healthcheck:** Verificar estado en `http://localhost:3000/api/health`

En este modo el código queda **horneado dentro de la imagen** (`COPY` en el `Dockerfile`). Si modificas un archivo, debes reconstruir:

```bash
docker compose up --build -d
```

#### 3.2 Modo desarrollo (recarga en vivo)

Para iterar sin reconstruir imágenes, el overlay `docker-compose.dev.yml` monta el código del host dentro de los contenedores:

```bash
npm run dev        # primer plano, con logs
npm run dev:up     # en segundo plano
```

Equivale a:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

| Servicio | Montaje | Efecto |
| :--- | :--- | :--- |
| **Frontend** | `./frontend/src` → `/app/src` | Los módulos ES y el CSS se leen del disco en cada request: guardas y recargas el navegador |
| **Frontend** | `./frontend/public` → `/app/public` | `index.html` se sirve actualizado |
| **Frontend** | `./frontend/server.js` → `/app/server.js` | Cambios en el servidor estático requieren `docker compose restart frontend` |
| **Backend** | `./backend/src` → `/app/src` | `node --watch` reinicia el proceso automáticamente al guardar |

En desarrollo el servidor envía `Cache-Control: no-cache`, de modo que el navegador no muestra versiones antiguas.

El pipeline de CI **no** usa este overlay: construye la etapa `test` dentro del contenedor y valida las imágenes de producción con `docker-compose.yml` ejecutando `node --test tests/acceptance/*.test.mjs`.

#### 3.3 Comandos útiles

```bash
npm run ps         # estado de los servicios
npm run logs       # logs en streaming
npm run smoke      # healthcheck + frontend en una línea
npm run down       # detener el stack
BASE_URL=http://localhost:5000 node --test tests/acceptance/*.test.mjs  # pruebas de aceptación
```

---

## 📊 Resumen de Entregables EFT y Base EP3

El detalle operativo de la entrega final, el mapa de requisitos hacia archivos y los comandos de EKS/Istio/CloudWatch se centralizan en [**`docs/EFT_ENTREGA.md`**](./docs/EFT_ENTREGA.md). La trazabilidad histórica de la etapa anterior se conserva en [**`docs/CHECKLIST_EP3.md`**](./docs/CHECKLIST_EP3.md).

| Área EFT | Implementación en el Repositorio | Estado |
| :--- | :--- | :---: |
| **GitFlow y Gobernanza** | Ramas `main`, `develop`, `feature/*`, `hotfix/*` ([`CONTRIBUTING.md`](./CONTRIBUTING.md)) + Branch Protection | 🟢 Implementado |
| **Pruebas en Contenedor** | Etapa `test` en `backend/Dockerfile` y `frontend/Dockerfile` (`node:24-alpine`, LCOV) | 🟢 Implementado |
| **Seguridad SAST / SCA / Secretos** | `npm audit`, Dependabot, Gitleaks, reglas propias, SonarCloud Quality Gate y Trivy | 🟢 Implementado |
| **Aceptación y Docker Hub** | `tests/acceptance/acceptance.test.mjs` sobre Docker Compose previo al push a Docker Hub | 🟢 Implementado |
| **Kubernetes AWS EKS + Istio** | `infra/eks/`, `k8s/` (Kustomize, HPA, PDB) y `k8s/istio/` (mTLS STRICT, HTTPS, afinidad) | 🟢 Implementado |
| **Observabilidad y CloudWatch** | `/metrics`, logs JSON, Prometheus/Kiali, Grafana y `infra/eks/3-cloudwatch.sh` (`Vicity-EFT`) | 🟢 Implementado |
| **Aprobación en Producción** | Environment `production` en GitHub Actions + verificación HTTPS + `rollout undo` si falla | 🟢 Implementado |

---

## 🔍 Trazabilidad, Gobernanza y Toma de Decisiones Técnicas

La trazabilidad del ciclo de vida vincula el control de versiones, las compuertas de seguridad, el artefacto inmutable, el despliegue orquestado y la observabilidad en tiempo real:

1. **Trazabilidad de Código a Clúster:** Cada imagen en Docker Hub y cada despliegue con Kustomize en AWS EKS se etiqueta con el hash SHA del commit (`$GITHUB_SHA`) y queda registrado en `kubernetes.io/change-cause` y `$GITHUB_STEP_SUMMARY`.
2. **Compuertas de Calidad y Seguridad (*Fail-Safe*):** Ningún artefacto se publica ni despliega sin superar las pruebas unitarias en contenedor, `npm audit`, Gitleaks, SonarCloud Quality Gate y el escaneo de Trivy con cero hallazgos `HIGH`/`CRITICAL` corregibles.
3. **Observabilidad para Toma de Decisiones Técnicas:** Prometheus, Kiali y AWS CloudWatch (`Vicity/CICD` + `Vicity/App`) permiten correlacionar duración del pipeline, cobertura LCOV, errores `5xx` y consumo de CPU del contenedor para gobernar el `HPA` y ejecutar rollbacks automáticos ante fallas en producción.
4. **Control de Cambios en Producción:** El Environment `production` exige aprobación humana previa al despliegue en EKS, y el trabajo previo se respalda de forma auditable en GitFlow.

---

## 🤖 Declaración de Uso Ético de Inteligencia Artificial

En cumplimiento con la política institucional de Duoc UC sobre el uso ético de inteligencia artificial ([bibliotecas.duoc.cl/ia](https://bibliotecas.duoc.cl/ia)):
* **Herramientas empleadas:** Claude Code (Anthropic) y Antigravity CLI.
* **Finalidad:** Apoyo en revisión del repositorio contra la pauta y generación/actualización de configuraciones técnicas (`ci.yml`, Dockerfiles, `k8s/`, `infra/`, pruebas de aceptación), diagramas Mermaid y estructura/borradores de documentación.
* **Validación:** El equipo revisa, valida y asume la responsabilidad de todo el contenido entregado.

---

## ✍️ Reflexiones Individuales y Justificaciones

La justificación de GitFlow frente a GitHub Flow y Trunk-Based Development, las justificaciones técnicas de la entrega y las reflexiones individuales de **Alexsander Rosales**, **Kevin Gallardo** y **Paulo Rivas** están documentadas en [**`docs/EFT_ENTREGA.md`**](./docs/EFT_ENTREGA.md#reflexiones-individuales).
