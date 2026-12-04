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
| Vault (dev VM) | `http://62.84.113.52:8200` |
| Helm repository in Nexus | `<nexus-helm-repo-url>` |
| ArgoCD application | `<argocd-app-url>` |
| Running app (Ingress) | `https://<login>.2sem.students-projects.ru` |

## Infrastructure and CI/CD

Pipeline is started manually in GitLab (Build → Pipelines → Run pipeline) with `OPERATION`:

| OPERATION | TF_ACTION | What runs |
|---|---|---|
| terraform | plan | checkov → terraform plan |
| terraform | apply | checkov → plan → apply → terratest |
| terraform | destroy | terraform destroy (manual) |
| ansible | — | Docker + Vault (dev mode) on the dev VM via `ansible/vault-playbook.yml` |
| k8s | — | build and push images → package Helm chart and upload it to Nexus (manual) |

- `infra/` — Yandex Cloud: VPC, security group (egress any, ingress 22 and 8200), VMs `dev` (ru-central1-a, static IP for Vault) and `prod` (ru-central1-d): a new cloud has a 2 vCPU per zone quota. State is stored in GitLab Terraform states (http backend, CI jobs authenticate with `CI_JOB_TOKEN`).
- `infra/.checkov.yml`, `infra/custom_policies/` — Checkov config (soft-fail) and a custom policy that requires labels on compute instances.
- `infra/test/` — Terratest: VMs exist, run and accept TCP on 22; prod VM has the expected security group.
- `ansible/` — roles `docker` and `vault`.
- `argocd/application.yaml` — ArgoCD Application that deploys the chart from Nexus.

CI/CD variables: `AUTHORIZED_KEY` (base64 of the service account key), `TF_VAR_ssh_public_key`, `SSH_PRIVATE_KEY` (file), `VAULT_DEV_ROOT_TOKEN`, `DOCKER_USER`, `DOCKER_PASSWORD`, `NEXUS_HELM_REPO`, `NEXUS_HELM_REPO_USER`, `NEXUS_HELM_REPO_PASSWORD`.

After `ansible` run, put the backend secrets into Vault (KV v2 mount `kv`, path `sausage-store`):

```bash
export VAULT_ADDR=http://62.84.113.52:8200 VAULT_TOKEN=<root-token>
vault kv put kv/sausage-store \
  spring.datasource.username=<user> \
  spring.datasource.password=<password> \
  spring.data.mongodb.uri=<mongodb-uri>
```
