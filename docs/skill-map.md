# Skill map

Which Claude Code skills to run for each kind of work, from starting a branch
to the merged pull request.

- "I" and "me" are the owner of this repo. "Claude" is the coding agent.
- [`CLAUDE.md`](../CLAUDE.md) and [`PLAN.md`](../PLAN.md) win over any skill.
  This guide supports the roadmap. It does not replace it.
- 🔴 means Claude stops and waits for me.
- The visual version is [`skill-map.html`](skill-map.html). Open it in a browser.

## Start

Type `/start-task` and one sentence about the task. It finds the roadmap step,
asks me questions, proposes a lane from this guide, and waits for my yes.

Then branch from current `main`:

```powershell
git switch main
git pull
git switch -c feature/<name>
```

Use `feature/`, `fix/`, `docs/` or `chore/`. Every change gets a pull request,
even docs and small fixes. Each roadmap step gets one branch and one pull
request, and 3a, 3b and 3c count as separate steps.

## Overview

```mermaid
flowchart LR
  S["/start-task"] --> L1["1 Roadmap step"]
  S --> L5["5 Bug"] & L6["6 Small fix"] & L7["7 Docs only"]
  L1 --> A{{"🔴 I approve the spec"}}
  A --> L2["2 API or container"]
  A --> L3["3 Infrastructure"]
  A --> L4["4 Pipeline and rollback"]
  L3 --> T{{"🔴 apply or destroy on real AWS"}}
  L2 & T & L4 & L5 & L6 & L7 --> F["Finish"]
  F --> P{{"🔴 push and open the PR"}} --> M{{"🔴 only I merge"}}
  classDef gate fill:#fdecec,stroke:#c4161c,color:#8f0f14
  class A,T,P,M gate
```

## Red gates

| 🔴 Claude stops before | Why |
|---|---|
| `terraform apply` or `terraform destroy` on real AWS | It costs money or deletes things |
| Adding an AWS service that `PLAN.md` does not list | It changes the plan |
| Opening any port other than 80 on AWS | It exposes the server. Ports on my own computer are fine when an approved spec names them |
| Pushing a branch or opening a pull request | The repo is public |
| Merging to `main` | Only I merge. From step 4, a merge is a deployment |
| Building a roadmap step | I approve its spec first |
| Starting step 3c | The step 3b checklist in `PLAN.md` must be ticked |
| Starting step 4 | `main` must be protected, as `PLAN.md` says |

After any session that used real AWS, Claude reminds me to run
`terraform destroy`.

## Roadmap steps

Every step starts in lane 1. The build part then uses another lane.

| Step | Build lane | What my computer needs |
|---|---|---|
| 1 API in Docker | 2 | Docker running, Python 3.12, pytest in `.venv` |
| 2 Terraform on Floci | 3, on Floci only | Docker running, Terraform, the Floci image |
| 3a Nginx on my computer | 2 | Docker running |
| 3b AWS account | None. I tick the checklist by hand | An MFA app |
| 3c Real deploy by hand | 3 | Docker running, Terraform, AWS CLI. The Session Manager plugin if I want a shell on the server |
| 4 GitHub Actions | 4, plus 3 for the GitHub login role | The same as 3c, plus the GitHub CLI |
| 5 Rollback | 4 | The same as step 4 |
| 6 README and demo video | 7 | A screen recorder |

## Lanes

Run the steps in order. *Optional* steps run only when the note applies.

### 1. Roadmap step

The main lane, for the current step in `PLAN.md` and nothing later.

1. `/mattpocock-skills:grilling`: question me until no decision is open.
2. `/mattpocock-skills:research`, *optional*: facts about AWS, Terraform or
   GitHub Actions, from official docs only. The facts and links go in the spec.
3. Write the spec in `specs/`, in the format of
   [spec 01](../specs/01-api-in-docker.md). It is the first commit.
4. 🔴 I approve the spec.
5. `/superpowers:writing-plans`, *optional*: only if the step is too big for
   its spec.
6. Build in the lane from the table above.

### 2. API or container

For `app/` and for Nginx.

1. Endpoints: `/mattpocock-skills:tdd`. Write the test first, one endpoint at
   a time.
2. Dockerfile or Nginx: build it, run it, and check `/health`.

### 3. Infrastructure

For `infra/`. No installed skill covers Terraform, so use the
[official docs](#no-skill-for-these).

1. `terraform fmt`, `terraform validate`, `terraform plan`.
2. Practise `apply` and `destroy` on Floci.
3. `/pstack:blast-radius`, *optional*: when the change touches IAM, networking
   or something that is already running.
4. Show me the plan in simple words: what it creates, what it could cost, and
   how to destroy it.
5. 🔴 I approve every `apply` and `destroy` on real AWS.

Floci stores firewall rules but does not enforce them
[by default](https://github.com/floci-io/floci). A pass on Floci does not prove
that only port 80 is open, so check that on the real server too.

### 4. Pipeline and rollback

For `.github/workflows/`.

1. `/pstack:blast-radius`: what could this workflow break or expose?
2. Write the workflow: OIDC login only, the fewest permissions that work, and
   every action pinned to a full commit SHA.
3. Step 5: test rollback with a deliberately broken version.

### 5. Bug or failed deploy

1. `/superpowers:systematic-debugging`: find the cause before changing code.
   Read the GitHub Actions log first, then the server through SSM.
2. `/pstack:tdd`: a failing test, then the fix. If a test is not practical, use
   the closest check and say which one.
3. If the fix touches lane 2, 3 or 4, follow that lane's checks and gates.

### 6. Small fix

One file with an obvious cause. Never for infra, IAM, secrets, workflows or the
Dockerfile. If that stops being true, change lanes.

1. Make the smallest fix.
2. Read the diff and confirm that nothing else changed.

### 7. Docs only

1. Edit the docs.
2. Check every command and link.
3. `git diff --check`.

## Finish

Every lane ends here.

1. `/superpowers:verification-before-completion`: run the checks and read the
   output. For a roadmap step, prove its "Done when" in `PLAN.md`.
2. `/code-review medium`: one pass. Lanes 6 and 7 skip it.
3. `/security-audit`, on this branch's changes only. Required for infra, IAM,
   workflows, the Dockerfile and anything that handles secrets.
4. If a review changed something, run step 1 again.
5. `/pstack:teach`, after a roadmap step: explain every new file until I can
   explain it myself.
6. After a step with a real decision, Claude gives me questions that help me
   write the entry in [`decisions.md`](decisions.md). Claude never writes it.
7. `/mattpocock-skills:pr` for the pull request text, then
   `/humanizer:humanizer` for the wording.
8. 🔴 Push and open the pull request.
9. 🔴 Only I merge. Then delete the branch.

If I ask for changes, go back to the lane's build steps and finish again.

## Where this guide overrides a skill

| Skill | Do this instead |
|---|---|
| `mattpocock-skills:research` | The subagent only reads and reports. Claude writes the facts into the spec |
| `superpowers:writing-plans` | Save the plan in `specs/`. Skip its question about how to run the plan: one agent builds it in the same session |
| `superpowers:systematic-debugging` | Use `pstack:tdd` where it asks for the superpowers TDD skill |
| `pstack:blast-radius` | One agent. Run its proof on my computer or on Floci, never on real AWS |
| `humanizer:humanizer` | Only remove AI-sounding wording. Add no opinions or personality |

One agent writes the code. Subagents only read. This also replaces the startup
messages from pstack and superpowers, which send work to
`pstack:poteto-mode` and `superpowers:brainstorming`.

## No skill for these

Use the official tools and docs.

| Topic | Docs |
|---|---|
| Terraform | [Terraform](https://developer.hashicorp.com/terraform/docs), [AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs) |
| AWS | [AWS documentation](https://docs.aws.amazon.com/) |
| Docker | [Docker docs](https://docs.docker.com/) |
| GitHub Actions | [GitHub Actions](https://docs.github.com/en/actions), [OIDC with AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws) |
| Floci | [Floci](https://github.com/floci-io/floci) |

## Skip

| Skill | Reason |
|---|---|
| `superpowers:test-driven-development` | `mattpocock-skills:tdd` replaces it |
| `superpowers:brainstorming` | `mattpocock-skills:grilling` replaces it |
| `pstack:poteto-mode`, `pstack:arena`, `pstack:swarm`, `pstack:thermos`, `pstack:interrogate`, `superpowers:subagent-driven-development`, `superpowers:dispatching-parallel-agents` | They use several agents |
| `/code-review` at max or ultra | Many agents, and ultra is billed |
| A full `security-audit` | Dozens of agents. Review the branch's changes only |
| `impeccable`, `frontend-design`, `design-taste-frontend` | Website design. This project has no website |
| `/ship`, `/steward` | They watch a pull request for days |

## Setup

The skills live on my computer, not in this repo. If one is missing, do its
step by hand and say so in the pull request.

| Skills | Source |
|---|---|
| `superpowers:*` | The `superpowers` plugin |
| `pstack:*` | The `pstack` plugin |
| `mattpocock-skills:*` | The `mattpocock-skills` plugin |
| `humanizer:humanizer` | The `humanizer` plugin, synced from my Claude account |
| `security-audit` | Copied to `~/.claude/skills/` |
| `/code-review` | Built into Claude Code |
