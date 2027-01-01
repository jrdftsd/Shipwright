# Cloud Infrastructure Automation Platform: Plan

## Goal
When I push to GitHub, my API is tested and deployed to AWS. If the new version is unhealthy, the previous version comes back by itself.

## MVP
The MVP is done when all of these are true:

- [ ] Terraform can create and destroy the whole environment
- [ ] The API runs in Docker behind Nginx on one EC2 server
- [ ] A push to `main` runs tests, builds an image and deploys it
- [ ] A broken version rolls back without me touching the server
- [ ] No AWS keys are stored in GitHub or in this repo

## Not now
Kubernetes, multiple servers, load balancer, RDS, custom domain, monitoring dashboards.

HTTPS is the first thing after the MVP. Until then, use test data only: no real users, passwords or logins over plain HTTP.

## Architecture
```mermaid
flowchart LR
    Dev[Push to GitHub] --> GA[GitHub Actions: test and build]
    GA -->|OIDC login| ECR[ECR: image storage]
    GA -->|SSM command| EC2
    ECR --> EC2[EC2: Nginx + API containers]
    User[User] -->|HTTP| EC2
    TF[Terraform] -.creates.-> EC2
    TF -.creates.-> ECR
```

## Tech stack
| Tool | Job |
|---|---|
| FastAPI + pytest | The app and its tests |
| Docker | Packages the app |
| Nginx | Receives requests and passes them to the app |
| Terraform | Creates the AWS resources |
| Floci | Free local practice for Terraform |
| AWS EC2, ECR, IAM, SSM | Server, image storage, permissions, remote commands |
| GitHub Actions | Tests, builds and deploys |

## Roadmap
Finish one step before starting the next. Write a short spec in `specs/` before each one.

| # | Step | Done when |
|---|---|---|
| 1 | API in Docker | `/health` works from a local container and tests pass |
| 2 | Terraform on Floci | `apply` and `destroy` both work locally |
| 3a | Nginx in front of the API, on my computer | `/health` works through Nginx on port 80 |
| 3b | AWS account | The step 3b checklist below is ticked |
| 3c | Real deploy by hand | `/health` opens through the server's public address |
| 4 | GitHub Actions | A merge to `main` changes the live `/version` |
| 5 | Rollback | A deliberately broken version recovers by itself, and the GitHub run shows as failed |
| 6 | README and demo video | Someone else can understand the project in 2 minutes |

After the MVP: HTTPS, then monitoring.

## How it runs
- I run Terraform by hand. GitHub Actions only tests, builds and deploys the app.
- The Terraform state file stays on my computer. It is never committed.
- Each AWS session: `terraform apply`, deploy, work, `terraform destroy`.
- `destroy` also deletes the stored images and the GitHub login role. So the workflow gets a manual "Run workflow" button to deploy again after `apply`.
- If no server is running, a merge to `main` still runs the tests, and the deploy stops with a clear message.

## Step 3b checklist
Do not open the AWS account before this step. A free plan account closes after 6 months or when its credits run out.

- [ ] MFA on the AWS root account
- [ ] Separate non-root login for daily work
- [ ] Budget alert set (it warns, it does not stop charges)

From step 3c on, run `terraform destroy` after each session.

## Before step 4
- [ ] `main` is protected: changes only through a pull request

Once the workflow exists, also require its tests to pass before a merge.
