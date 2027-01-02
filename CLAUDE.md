# Instructions for the coding agent

Read `PLAN.md` first, then the current spec in `specs/`.

## How to work
- Work on one roadmap step at a time. Do not build later steps early.
- If a spec is unclear, ask before writing code.
- Write the test first for API endpoints.
- For Terraform, run `terraform fmt`, `terraform validate` and `terraform plan`.
- Explain each new file in simple words. I need to be able to explain it in an interview.
- Prefer the simplest option that meets the spec.

## Never do without my approval
- `terraform apply` or `terraform destroy` on real AWS
- Adding an AWS service that is not listed in `PLAN.md`
- Opening a port other than 80
- Pushing to `main`

## Security rules
- Never write secrets, AWS keys or `.env` values into files, logs or commits.
- GitHub Actions logs in to AWS with OIDC, not stored access keys.
- Use SSM to reach the server. Do not open SSH (port 22).
- Give IAM roles only the permissions they need.

## Folders
- `app/`: FastAPI app, tests, Dockerfile
- `nginx/`: Nginx config
- `infra/`: Terraform
- `.github/workflows/`: CI/CD
- `specs/`: one spec per roadmap step
- `docs/decisions.md`: my decisions, written by me

## Starting a task
- Start with `/start-task` and one sentence about the task, before any code or branch.
- `docs/skill-map.md` says which skills to run and where to stop for my approval. `docs/skill-map.html` is the visual version.
- This file and `PLAN.md` win over any skill.
- Every change goes through a branch and a pull request. Only I merge.
- After any session that used real AWS, remind me to run `terraform destroy`.
