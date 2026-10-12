# Terraform review prompt for ChatGPT

Read Terraform Teacher.md before starting this review.
Replace `<TEACHING_COMMIT>` with the exact commit supplied in the lesson delivery.
The commit, rather than a moving branch, identifies the teaching material.

Copy this prompt into ChatGPT:

> I have finished the Terraform fundamentals lesson for Order Processing Lab.
> Use repository `cherrykrishcopilot2/handson-learning-technologies-locally` at commit `<TEACHING_COMMIT>`.
> Read `labs/stage-01-terraform/Terraform Teacher.md`, `README.md`, `versions.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `STATE_AND_PLAN_GUIDE.md`, and `Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md` at that commit.
> This repository is private. If you cannot access those files at that revision, ask me to attach their contents. Do not claim you read inaccessible files.
> Assess my understanding using short, simple English. Ask one question at a time and wait for my answer.
> Cover provider, resource, variable, output, kubeconfig/context, Terraform address versus Kubernetes name, configuration versus live object versus state, init/validate/plan/show/apply/destroy, drift versus changing desired configuration, in-place update versus replacement, state scope, and readable generated files.
> Use scenarios from the existing namespace exercise. Ask me to predict results and explain failures before showing the answer.
> Explain mistakes briefly, then check the same concept with a different scenario.
> At the end, give a table with concept, my demonstrated understanding, corrections, and remaining practice. Give me a short summary to paste back into Codex.
> Keep conceptual understanding separate from practical completion. An earlier agent run does not prove that I repeated the exercise.
> Do not mark the Kubernetes, Docker, or Terraform practical checkpoints complete without my own execution evidence.

The review is for assessment after teaching. Codex continues teaching without in-chat quiz interruptions.
