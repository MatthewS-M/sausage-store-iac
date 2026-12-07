# Sausage Store

![image](https://user-images.githubusercontent.com/9394918/121517767-69db8a80-c9f8-11eb-835a-e98ca07fd995.png)


## Technologies used

* Frontend – TypeScript, Angular.
* Backend  – Java 16, Spring Boot, Spring Data.
* Database – H2.

## Installation guide
### Backend

Install Java 16 and maven and run:

```bash
cd backend
mvn package
cd target
java -jar sausage-store-0.0.1-SNAPSHOT.jar
```

### Frontend

Install NodeJS and npm on your computer and run:

```bash
cd frontend
npm install
npm run build
npm install -g http-server
sudo http-server ./dist/frontend/ -p 80 --proxy http://localhost:8080
```

Then open your browser and go to [http://localhost](http://localhost)

## Links for review

| What | Link |
|---|---|
| GitLab project (pipelines, Terraform state) | https://cloud-services-engineer.gitlab.students-projects.ru/s16337957/sausage-store |
| Vault (dev VM) | `http://51.250.65.100:8200` |
| Helm repository in Nexus | https://nexus.infra.students-projects.ru/repository/s16337957-helm/ |
| ArgoCD application | https://argocd.infra.students-projects.ru/applications/argocd/sausage-store-s16337957 |
| Running app (Ingress) | https://sausage-s16337957.2sem.students-projects.ru |

## Infrastructure and CI/CD

Pipeline is started manually in GitLab (Build → Pipelines → Run pipeline) with `OPERATION`:

| OPERATION | TF_ACTION | What runs |
|---|---|---|
| terraform | plan | checkov → terraform plan |
| terraform | apply | checkov → plan → apply → terratest |
| terraform | destroy | terraform destroy (manual) |
| ansible | — | Docker + Vault (dev mode) on the dev VM via `ansible/vault-playbook.yml` |
| k8s | — | build and push images → package Helm chart and upload it to Nexus (manual); with `CHART_ONLY=true` only the chart is packaged, without rebuilding images |

- `infra/` — Yandex Cloud: VPC, security group (egress any, ingress 22, 8200 and 80), VMs `dev` (ru-central1-a, static IP for Vault) and `prod` (ru-central1-d): a new cloud has a 2 vCPU per zone quota. State is stored in GitLab Terraform states (http backend, CI jobs authenticate with `CI_JOB_TOKEN`).
- `infra/.checkov.yml`, `infra/custom_policies/` — Checkov config (soft-fail) and a custom policy that requires labels on compute instances.
- `infra/test/` — Terratest: VMs exist, run and accept TCP on 22; prod VM has the expected security group.
- `ansible/` — roles `docker` and `vault`. Vault listens on 8200 and is also published on port 80: the course Kubernetes cluster lets pods out only to ports 80 and 443, so the backend reads Vault through port 80.
- `sausage-store-chart/` — umbrella chart: frontend (Ingress), backend (Vault, VPA), backend-report (HPA), infra (PostgreSQL, MongoDB). Requests and limits fit the namespace quota (requests 2 CPU / 1000Mi, limits 3 CPU / 2500Mi), including a backend rolling update and HPA at max. VPA is rendered only if the cluster has the `autoscaling.k8s.io/v1` API. All pods run under the `restricted` Pod Security Standard (non-root numeric UIDs, no privilege escalation, all capabilities dropped, RuntimeDefault seccomp); nginx serves port 80 as uid 101 via the `net.ipv4.ip_unprivileged_port_start` sysctl. The backend has a startup probe and an init container `vault-check` that writes Vault response codes to the pod status. The MongoDB user is created by a Job that ArgoCD runs as a Sync hook right after MongoDB.
- `argocd/application.yaml` — ArgoCD Application: chart `1.0.*` from Nexus, auto-sync; the backend Vault token is set as the `global.vault.vaultToken` parameter in ArgoCD, not in git.

CI/CD variables: `AUTHORIZED_KEY` (base64 of the service account key), `TF_VAR_ssh_public_key`, `SSH_PRIVATE_KEY` (file), `VAULT_DEV_ROOT_TOKEN`, `VAULT_APP_TOKEN`, `DOCKER_USER`, `DOCKER_PASSWORD`, `NEXUS_HELM_REPO`, `NEXUS_HELM_REPO_USER`, `NEXUS_HELM_REPO_PASSWORD`.

The `ansible` run also puts the backend settings into Vault (KV v2 mount `kv`, path `sausage-store`: `spring.datasource.username`, `spring.datasource.password`, `spring.data.mongodb.uri`) and creates the backend token `VAULT_APP_TOKEN` with a read-only policy on this path. Check by hand:

```bash
export VAULT_ADDR=http://51.250.65.100:8200 VAULT_TOKEN=<root-token>
vault kv get kv/sausage-store
```
