---
name: start-task
description: Start a Shipwright task before any code or branch exists. Use when beginning a roadmap step, an API, container, Terraform or workflow change, a bug or failed deploy, a small fix or a docs change, or when the user types /start-task.
---

# start-task

The lanes, their skills, the red gates and the finish steps live in
[`docs/skill-map.md`](../../../docs/skill-map.md). Read it in full first, with
`CLAUDE.md` and `PLAN.md`. Where they disagree, `CLAUDE.md` and `PLAN.md` win.

## 1. Find the roadmap step

The current step is the first roadmap row in `PLAN.md` whose "Done when" has no
proof yet. Look for proof in `specs/`, `app/`, `infra/`, `.github/workflows/`,
the checklists in `PLAN.md` and the merged pull requests.

If the step has a gate before it, such as an unticked checklist, stop and show
me what is missing. If the task belongs to a later step, say so and stop.

Done when you can name the step and the evidence for it in one line.

## 2. Ask

Ask 3 to 5 numbered questions in one message, each with your recommended
answer. One question is enough for a small fix or a docs change. Look up facts
yourself and ask me only for decisions:

- what done looks like, and how I will check it
- what is out of scope
- whether it touches AWS, IAM, ports, secrets or cost

In the Roadmap step lane, these questions are the first round of `grilling`.

Done when every question has an answer.

## 3. Propose

Reply with:

- the roadmap step, the lane and the branch name
- the lane's skills and the finish steps, as one numbered list
- each optional skill you include, with a short reason
- every red gate this task will reach
- any tool or skill that is missing, marked "by hand". List it, and leave
  installing to me

Done when I say yes. Until then, create no branch and write no file.

## 4. Run

Create the branch as the guide describes. If there is uncommitted work, ask me
what to do with it first.

Run the list in order. Before each item, say which one it is, for example
"3 of 9: write the spec". Apply the guide's "Where this guide overrides a
skill" section. At each red gate, stop and wait for my answer. A yes covers
that one action only.

Done when the finish steps are complete and the pull request is open. Merging
is mine.

If the session used real AWS, end with a reminder to run `terraform destroy`.
