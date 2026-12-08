# Pies para qué – TFI Desarrollo de Aplicaciones Web

Trabajo Final Integrador de **Ana Inés Lazarte González** (UNSTA – Tecnicatura en Desarrollo de Software).

Pies para qué es una app para gestionar un gimnasio de acrobacia aérea: las alumnas reservan sus clases desde el celular y la administradora controla cupos y planes.

- **MVP funcionando (Fase 1):** https://piesparaque.vercel.app
- **Este repositorio:** la evolución de la arquitectura (Fases 2 a 4).

## Estructura

| Carpeta | Qué tiene | Fase |
|---|---|---|
| `microservicios/` | Esqueleto de los 4 servicios en NestJS (gateway, usuarios, turnos, notificaciones), cada uno con su Dockerfile, y el `docker-compose.yml` que los levanta con RabbitMQ y PostgreSQL | 2 |
| `k8s/` | Manifiesto de Kubernetes de Turnos: Deployment, Service y auto-scaling (HPA de 2 a 6 copias) | 3 y 4 |
| `infra/` | Terraform: red, cluster EKS, base RDS con réplica y Redis. Un archivo de variables por ambiente (qa, uat, prod) | 4 |
| `.github/workflows/` | Pipeline de GitHub Actions: compila, corre los tests y arma la imagen Docker de cada servicio | 4 |

## Ramas (GitFlow simplificado)

| Rama | Ambiente |
|---|---|
| `feature/*` | DESA (local) |
| `develop` | QA |
| `main` | UAT y PROD (con aprobación manual) |

## Cómo levantarlo en local (ambiente DESA)

```bash
cd microservicios
docker compose up --build
```

- Gateway: http://localhost:3000
- Panel de RabbitMQ: http://localhost:15672 (guest / guest)
