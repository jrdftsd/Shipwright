# Cloud Infrastructure Automation Platform

A personal project for automatically testing and deploying a containerized API to AWS, with rollback when a release is unhealthy.

**Status:** in progress, step 3 of 6. See [PLAN.md](PLAN.md) for the architecture and roadmap.

## Planned stack
FastAPI, Docker, Nginx, Terraform, GitHub Actions, AWS (EC2, ECR, IAM, SSM)

## Run locally
You need Docker. This starts the API with Nginx in front of it. Run it from the project folder:

```powershell
docker compose up --build -d
```

Then open `http://localhost/health` and `http://localhost/version`. If you see error 502, the API is still starting, so wait a second and refresh.

Stop both containers:

```powershell
docker compose down
```

## Run the tests
You need Python 3.12.

```powershell
python -m venv .venv
.venv\Scripts\python -m pip install -r app/requirements-dev.txt
.venv\Scripts\python -m pytest app
```

## Practise the infrastructure locally
You need Docker and Terraform 1.17. This uses [Floci](https://github.com/floci-io/floci), a free local copy of AWS. It never touches a real AWS account.

Floci gets access to your Docker socket, which gives it full control of Docker on your computer. It also has no login, so do not open websites you do not trust while it runs. Stop it when you finish.

```powershell
docker compose -f infra/floci/compose.yaml up -d
terraform -chdir=infra init
terraform -chdir=infra apply
terraform -chdir=infra destroy
docker compose -f infra/floci/compose.yaml down -v
```

Always run `destroy` before you stop Floci. The fake server is empty for now: the API does not run on it yet.
