# Terraform review prompt for ChatGPT

Read Terraform Teacher.md before starting this review.
Published review revision: `fa03dd22d6d85173d6b96c3294be2274c34888f3`.
The continuous walkthrough was introduced in `79c504df25c9d6d917110f417534d39347286020`.
The commit, rather than a moving branch, identifies the teaching material.

## Pushed Terraform topic history

Verified on 2026-10-12 from topic-file history reachable through `origin/main`.
Shared documentation commits are included when they changed the Terraform stage or lesson.
Local-only workflow commit `2c55b80` is not part of this published list.

| Commit, in chronological order | Purpose |
| --- | --- |
| `4332dd4270a04990e20a56f7ca97fd01d8c24e56` | docs: add stage goals and learning checklists |
| `a5cd584a736b219f0456c5f7f2212eb63c0ffc03` | feat(learning): add verified Stage 1 Terraform namespace lab |
| `08327fe25dad648a53a1f1c310ceacbe751d67f7` | docs(learning): explain code with simple technical comments |
| `d5bd99d54dd8093f9db3dffd5d85010bf25efebc` | docs(learning): add readable plan and state inspection |
| `451f965a289acd20c6196fb469064bdb776ae8df` | docs(learning): add guided Terraform teacher lesson |
| `870b55741033523f9a8e6400164d142e0b096472` | feat(learning): prepare readable Terraform plan and state copies |
| `c5553058b2748c2cf622ac7a211c80a41c129949` | docs(learning): record standing commit and push permission |
| `de40631b824f532b88295a39dadb821f3b695b7d` | docs(learning): propose application-driven technology milestones |
| `3299e2bce9803a8b93a9eaee92b15e2c31850d29` | docs(learning): add Mermaid lessons and rename order processing lab |
| `dd0ffbb654adfe6743b87ce5ead31365e3ee542a` | docs(terraform): begin guided learner checkpoint |
| `1ad1b53e9165af1086e41166da456080f05d868c` | docs(audit): record Terraform lesson delivery |
| `77b0e185f13d54a18fa0db8e7b3656360d897a10` | docs(terraform): record first learner answer and drift feedback |
| `79c504df25c9d6d917110f417534d39347286020` | docs(terraform): teach continuously and delegate review to ChatGPT |
| `fa03dd22d6d85173d6b96c3294be2274c34888f3` | docs(audit): record teaching delivery and project-only save preference |

Copy this prompt into ChatGPT:

> I have finished the Terraform fundamentals lesson for Order Processing Lab.
> Use private repository `cherrykrishcopilot2/handson-learning-technologies-locally` at published revision `fa03dd22d6d85173d6b96c3294be2274c34888f3`.
> Review these pushed topic commits chronologically: `4332dd4`, `a5cd584`, `08327fe`, `d5bd99d`, `451f965`, `870b557`, `c555305`, `de40631`, `3299e2b`, `dd0ffbb`, `1ad1b53`, `77b0e18`, `79c504d`, `fa03dd2`. The table above gives their full IDs and purposes.
> Use earlier changes as history and the latest published files as the current lesson. Do not let older instructions override later decisions.
> Read `labs/stage-01-terraform/Terraform Teacher.md`, `README.md`, `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `STATE_AND_PLAN_GUIDE.md`, and `Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md` at that commit.
> This repository is private. If you cannot access those files at that revision, ask me to attach their contents. Do not claim you read inaccessible files.
> Assess my understanding using short, simple English. Ask one question at a time and wait for my answer.
> Cover provider, resource, variable, output, kubeconfig/context, Terraform address versus Kubernetes name, configuration versus live object versus state, init/validate/plan/show/apply/destroy, drift versus changing desired configuration, in-place update versus replacement, state scope, and readable generated files.
> Use scenarios from the existing namespace exercise. Ask me to predict results and explain failures before showing the answer.
> Explain mistakes briefly, then check the same concept with a different scenario.
> At the end, give a table with concept, my demonstrated understanding, corrections, and remaining practice. Give me a short summary to paste back into Codex.
> Keep conceptual understanding separate from practical completion. An earlier agent run does not prove that I repeated the exercise.
> Do not mark the Kubernetes, Docker, or Terraform practical checkpoints complete without my own execution evidence.
> This review covers the Kubernetes-provider introduction to Terraform. Provisioning S3, DynamoDB and SQS through the AWS provider in external LocalStack is the next planned slice. Terragrunt will organize that same Terraform module after its resource lifecycle works. Those implementations are not completed in these commits.

The review is for assessment after teaching. Codex continues teaching without in-chat quiz interruptions.
