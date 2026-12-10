# Tabla de evidencias: guía rápida para la presentación EFT

Abre los enlaces de **Ruta de la demo** en pestañas y en ese orden. Lo demás sirve para responder preguntas.

## Antes de empezar

- [ ] Iniciar el laboratorio de AWS y entrar a la consola desde ahí; si no, los enlaces de AWS no abren.
- [ ] Comprobar que la aplicación carga. El navegador advierte por el certificado autofirmado: aceptar y continuar.
- [ ] Tener `kubectl` instalado y conectado: `aws eks update-kubeconfig --region us-east-1 --name vicity-eks`
- [ ] Iniciar sesión en GitHub.

## Ruta de la demo

| # | Tema | Qué mostrar | Abrir |
|:-:|---|---|---|
| 1 | GitFlow (IE1, IE2) | Para qué sirve cada rama | [Tabla de ramas][ramas] |
| 2 | Flujo con PR (IE3) | Un hotfix hacia `main` y su regreso a `develop` | [PR #17][pr17] → [PR #18][pr18] |
| 3 | Pipeline (IE4, IE9) | Las etapas en verde, desde las pruebas hasta EKS | [Ejecución en `main`][run] |
| 4 | Contenedores (IE6, IE7) | Etapa `test` e imagen final sin root | [Dockerfile][docker] |
| 5 | Seguridad (IE8, IE9) | El pipeline detenido por SonarCloud | [Ejecución fallida][sonarfail] |
| 6 | Escalabilidad (IE8) | De 2 a 5 réplicas, con CPU objetivo de 60 % | [hpa.yaml][hpa] |
| 7 | Orquestación (IE10) | La aplicación funcionando y sus pods | [Aplicación][app] + `kubectl -n vicity get pods,hpa` |
| 8 | Monitoreo (IE11, IE12) | Duración, cobertura, CPU, disponibilidad y errores | [Dashboard Vicity-EFT][dash] |

## Evidencias por indicador

### Repositorio y GitFlow

| IE | Qué mostrar | Enlace |
|---|---|---|
| IE1, IE2 | Elección de GitFlow frente a otros modelos | [EFT_ENTREGA.md][gitflow] |
| IE1, IE2 | Ramas existentes | [Ramas][branches] |
| IE3 | Funcionalidad nueva: `feature/eks-istio` → `develop` | [PR #20][pr20] |
| IE3 | Arreglo urgente: `hotfix/cross-spawn-cve` → `main` | [PR #17][pr17] |
| IE3 | Paso final a producción: `release/eft` → `main` | [PR #25][pr25] |
| IE5 | Convenciones de ramas y commits | [Ramas][contrib] · [Commits][commits] |

### Pipeline, Docker y pruebas

| IE | Qué mostrar | Enlace |
|---|---|---|
| IE4 | Pipeline completo | [ci.yml][ci] |
| IE9 | Disparadores: push y PR a `main` y `develop` | [ci.yml, línea 15][trigger] |
| IE2, IE7 | Pruebas unitarias dentro del contenedor | [Dockerfile][docker] · [ci.yml, línea 43][citest] |
| IE6 | Imagen de producción sin `npm` y sin root | [Dockerfile, línea 20][dockerprod] |
| IE7 | Publicación en Docker Hub | [ci.yml, línea 231][publish] |
| IE7 | Imágenes etiquetadas con el SHA del commit | [Backend][hubb] · [Frontend][hubf] |

### Seguridad y calidad

| IE | Qué mostrar | Enlace |
|---|---|---|
| IE8 | Dependencias: `npm audit` y Dependabot | [ci.yml, línea 83][audit] · [dependabot.yml][dependabot] |
| IE8 | Secretos: Gitleaks en todo el historial | [ci.yml, línea 105][gitleaks] |
| IE8 | SonarCloud: Quality Gate aprobado | [SonarCloud][sonar] · [ci.yml, línea 160][cisonar] |
| IE8 | Imágenes: Trivy | [ci.yml, línea 187][trivy] |
| IE9 | Bloqueo por SonarCloud (PR #21) | [Job fallido][sonarfail] |
| IE9 | Bloqueo por una clave expuesta (PR #16) | [Job fallido][secretfail] |
| IE9 | Bloqueo por pruebas fallidas (PR #7, abierto a propósito) | [PR #7][pr7] · [Job fallido][testfail] |

### Kubernetes, Istio y escalabilidad

| IE | Qué mostrar | Enlace |
|---|---|---|
| IE10 | Despliegue automático en EKS | [Job de producción][jobprod] · [ci.yml, línea 265][ciprod] |
| IE10 | Clúster en AWS | [EKS vicity-eks][eks] |
| IE10 | Réplicas, sondas y límites | [backend-deployment.yaml][deploy] |
| IE8 | Escalado automático y disponibilidad mínima | [hpa.yaml][hpa] · [pdb.yaml][pdb] |
| IE12 | Istio: HTTPS y redirección desde HTTP | [gateway.yaml][gateway] |
| IE12 | Istio: mTLS `STRICT` y control de acceso | [security.yaml][security] |
| IE12 | Istio: misma réplica para cada cliente | [traffic.yaml][traffic] |
| IE9 | Vuelta atrás si falla la verificación (configurada; no se ha activado) | [ci.yml, línea 340][rollback] |

### Monitoreo, logs y cumplimiento

| IE | Qué mostrar | Enlace |
|---|---|---|
| IE11, IE12 | Dashboard | [Vicity-EFT][dash] · [dashboard.json][dashjson] |
| IE11 | Alarmas | [CloudWatch][alarms] |
| IE11 | Logs de la aplicación | [CloudWatch Logs][logs] |
| IE12 | Métricas que envía el pipeline | [ci.yml, línea 350][metrics] |
| IE13 | Pruebas de aceptación antes de producción | [Pruebas][accept] · [Job][jobaccept] |
| IE13 | Revisión aprobada por otro integrante | [PR #13][pr13] · [PR #16][pr16] |
| IE13 | Reglas de protección de ramas | [branch-protection-rules.json][protect] |

## Comandos para mostrar en vivo

| Para mostrar | Comando |
|---|---|
| Pods, escalado y servicios | `kubectl -n vicity get pods,hpa,svc` |
| Versión desplegada (SHA) | `kubectl -n vicity get deploy -o wide` |
| mTLS activo | `kubectl -n vicity get peerauthentication` |
| Logs en JSON | `kubectl -n vicity logs deploy/vicity-backend -c backend --tail=10` |
| Historial de despliegues | `kubectl -n vicity rollout history deploy/vicity-backend` |
| Escalado con carga (3 min) | `infra/eks/prueba-autoscaling.sh` |

## Si algo falla

| Problema | Alternativa |
|---|---|
| No abre la aplicación o AWS | Mostrar la [última ejecución en verde][run] y las capturas guardadas antes |
| El pipeline en vivo demora | Un PR tarda unos 2 minutos y un despliegue unos 6: iniciarlo al comienzo |
| Vencieron las credenciales del laboratorio | `infra/eks/actualizar-secretos.sh` con las nuevas |

> Documento preparado con apoyo de Claude Code (Anthropic). Ver la [declaración de uso de IA][ia].

[ramas]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/docs/EFT_ENTREGA.md#ramas-ie5
[gitflow]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/docs/EFT_ENTREGA.md#por-qué-elegimos-gitflow-ie1-ie2
[ia]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/docs/EFT_ENTREGA.md#uso-de-inteligencia-artificial
[branches]: https://github.com/iTzAsaro/pruebaDevops3/branches/all
[contrib]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/CONTRIBUTING.md#2-estrategia-de-ramificación-gitflow
[commits]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/CONTRIBUTING.md#3-convención-de-mensajes-de-commit-conventional-commits
[pr7]: https://github.com/iTzAsaro/pruebaDevops3/pull/7
[pr13]: https://github.com/iTzAsaro/pruebaDevops3/pull/13
[pr16]: https://github.com/iTzAsaro/pruebaDevops3/pull/16
[pr17]: https://github.com/iTzAsaro/pruebaDevops3/pull/17
[pr18]: https://github.com/iTzAsaro/pruebaDevops3/pull/18
[pr20]: https://github.com/iTzAsaro/pruebaDevops3/pull/20
[pr25]: https://github.com/iTzAsaro/pruebaDevops3/pull/25
[run]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/48446788950
[jobprod]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/48446788950/job/148813850355
[jobaccept]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/48446788950/job/148813523934
[sonarfail]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/48433410788/job/148765928445
[secretfail]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/46079121388/job/140773798679
[testfail]: https://github.com/iTzAsaro/pruebaDevops3/actions/runs/44811447992/job/136548747380
[ci]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml
[trigger]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L15-L19
[citest]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L43
[audit]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L83
[gitleaks]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L105
[cisonar]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L160
[trivy]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L187
[publish]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L231
[ciprod]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L265
[rollback]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L340
[metrics]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/workflows/ci.yml#L350
[dependabot]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/dependabot.yml
[protect]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/.github/branch-protection-rules.json
[docker]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/backend/Dockerfile#L9-L30
[dockerprod]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/backend/Dockerfile#L20-L30
[deploy]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/backend-deployment.yaml
[hpa]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/hpa.yaml
[pdb]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/pdb.yaml
[gateway]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/istio/gateway.yaml
[security]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/istio/security.yaml
[traffic]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/k8s/istio/traffic.yaml
[dashjson]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/infra/cloudwatch/dashboard.json
[accept]: https://github.com/iTzAsaro/pruebaDevops3/blob/main/tests/acceptance/acceptance.test.mjs
[sonar]: https://sonarcloud.io/project/overview?id=iTzAsaro_pruebaDevops3
[hubb]: https://hub.docker.com/r/itzalexd/vicity-backend/tags
[hubf]: https://hub.docker.com/r/itzalexd/vicity-frontend/tags
[app]: https://a77f06f1d9a1c42df8d433de868ded2a-1771593873.us-east-1.elb.amazonaws.com
[dash]: https://us-east-1.console.aws.amazon.com/cloudwatch/home?region=us-east-1#dashboards/dashboard/Vicity-EFT
[alarms]: https://us-east-1.console.aws.amazon.com/cloudwatch/home?region=us-east-1#alarmsV2:
[logs]: https://us-east-1.console.aws.amazon.com/cloudwatch/home?region=us-east-1#logsV2:log-groups/log-group/$252Faws$252Fcontainerinsights$252Fvicity-eks$252Fapplication
[eks]: https://us-east-1.console.aws.amazon.com/eks/clusters/vicity-eks?region=us-east-1
