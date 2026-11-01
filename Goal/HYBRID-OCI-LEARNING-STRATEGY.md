# Order Processing Lab: hybrid OCI learning strategy

Date: 2026-10-18 (Asia/Calcutta). Status: proposed design for review. No OCI account or resource is confirmed.

## Purpose and evidence

Keep the local lab as the complete learning path. Consider Oracle Cloud Infrastructure (OCI) Always Free for selected Dev exercises. The target OCI usage charge is ₹0. This document records a design choice for discussion. It does not approve a cloud deployment.

The [goals index](<0) goals.md>) and [Stage 2 goal](STAGE-02-TERRAGRUNT-FUNDAMENTALS.md) define the current course. [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) records historical Terraform and LocalStack lifecycle checks. Those checks do not prove current runtime health. The user-provided OCI context handoff and the design discussion on 2026-10-18 supply the priorities below. The handoff is an external reference in this chat; it has no confirmed durable repository location.

Oracle's [Free Tier guide](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier.htm) and [Always Free resource guide](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm) describe the published account and resource rules. The guides were checked for the discussion on 2026-10-18. They do not verify this user's account, home region, remaining allowance, or available capacity. Recheck them before any deployment.

## Decision priorities

Use these priorities in order: avoid OCI usage charges, preserve existing learning work and Terraform state, gain real cloud practice, reduce laptop CPU and RAM use where useful, make the environment easy to rebuild, and avoid duplicate configuration.

## Compare the approaches

| Approach | Learning benefit | Cost and capacity | Effect on existing work |
| --- | --- | --- | --- |
| Local only | Teaches the complete course with Minikube, Docker, LocalStack, and Terraform. Cloud networking remains a local analogy. | Avoids OCI usage charges. Laptop CPU and RAM remain limits. | Keeps the simplest route and all existing state. |
| OCI only | Adds real cloud networking and remote operations. | Depends on free account status, eligible resources, and home-region capacity. It has the highest cloud cost risk. | Requires rebuilding exercises and weakens the useful local baseline. |
| Hybrid, recommended | Keeps repeatable local work and adds selected real cloud exercises. | The local course continues when OCI is unavailable. Each OCI resource needs a cost check. | Keeps existing work, but requires a separate environment and state boundary. |

## Recommended target architecture

```mermaid
flowchart LR
    N01["1. Repository and GitHub Actions"] --> N02["2. Local lab"]
    N01 --> N03["3. Optional OCI Dev"]
    N02 --> N04["4. Minikube and Docker"]
    N02 --> N05["5. LocalStack and AWS Terraform state"]
    N03 --> N06["6. OCI network and eligible ARM64 VM"]
    N06 --> N07["7. K3s if capacity permits"]
    N04 --> N08["8. Order Processing Lab"]
    N07 --> N08
```

This diagram shows a target, not an observed deployment. An arrow means that the source supplies configuration or a place to run the next component. The application can run independently in either cluster. Minikube and K3s are separate Kubernetes clusters. OCI access to laptop-hosted LocalStack is not established.

Keep Windows, WSL2, Docker Desktop, Minikube, LocalStack, the existing `order_storage` module, its Terraform state, application source, tests, and task history on the laptop. Keep source and state backups outside any OCI virtual machine (VM). An OCI Dev exercise could use a Virtual Cloud Network, subnet, eligible ARM64 Linux VM, and K3s after separate eligibility and capacity checks. Staging and Production remain configuration examples. Do not deploy duplicate environments to represent them.

Terraform owns provider-specific infrastructure. The AWS provider manages only the LocalStack exercise. A separate OCI provider configuration would own any future OCI resources. Give each ownership boundary its own state. Preserve the existing LocalStack state and resource addresses when Stage 2 adds Terragrunt. Terragrunt may supply shared inputs and dependency order. It must not silently move or recreate those resources.

## Stage allocation

Stages 0 through 7 form the core course. Stages 8 through 10 are extensions. This table allocates learning exercises. It does not mark a learner checkpoint complete.

| Stage | Existing goal | Primary place | Optional OCI exercise |
| --- | --- | --- | --- |
| 0 | Workstation and cluster | Local | Check remote Linux access and VM health later. |
| 1 | Terraform fundamentals | Local | Repeat the plan and state workflow with separate OCI resources later. |
| 2 | Terragrunt fundamentals | Local | Add OCI Dev inputs and dependencies only after the local state-preserving lesson. |
| 3 | Docker and Kubernetes apps | Local | Run Order Processing Lab on K3s if the VM has enough capacity. |
| 4 | Kustomize and configuration | Local | Reuse the application base with a small Dev overlay. |
| 5 | Helm basics | Local | Reuse suitable charts after ARM64 and resource checks. |
| 6 | Argo CD and GitOps | Local | Test remote GitOps after secure access and image delivery are ready. |
| 7 | Istio and traffic | Local | Consider only after measured OCI capacity supports it. |
| 8 | Identity and persistence | Local | Study OCI identity or storage separately after an eligibility check. |
| 9 | TLS and operations | Local | Practise remote TLS, monitoring, and recovery if approved. |
| 10 | Optional cloud and enterprise extensions | LocalStack remains local | Select one OCI Dev exercise if it adds distinct learning value. |

## How the tools fit together

1. Terraform creates infrastructure and records what it owns in state. Keep local and OCI state separate.
2. Terragrunt can share inputs and order Terraform units. It does not replace Terraform state.
3. Kubernetes runs Order Processing Lab. Minikube is the local cluster. K3s is a possible OCI cluster.
4. Kustomize sets environment-specific Kubernetes values. Helm packages selected components. Use one owner for each deployed object.
5. GitHub Actions can check source, render configuration, and build images. A hosted runner cannot reach laptop Minikube without a deliberate connection. A remote cluster also needs an image it can pull. Check registry cost and ARM64 image support before selecting one.
6. Argo CD can reconcile approved application configuration from Git into a cluster. It does not build images. Define when Argo CD takes ownership from manual `kubectl` work.

## Learning order and fallback

1. Recheck the local baseline and protect its current state before a new lab change.
2. Finish local Terraform understanding. Add Terragrunt around the existing LocalStack resources without unplanned state migration.
3. Build and run Order Processing Lab on Minikube. Learn Kustomize, Helm, GitHub Actions, and Argo CD in the current stage order.
4. Continue local traffic, identity, persistence, TLS, and operations exercises. Use one optional extension at a time.
5. In a separate approved task, verify OCI account status, home region, current resource rules, and available capacity. Decide whether one Dev exercise is worth its extra complexity.
6. If OCI remains suitable and separately approved, create only the selected Dev resources. Observe, troubleshoot, recover, and record the result. Keep the local exercise available.

If OCI free capacity is unavailable, continue every stage locally. Do not upgrade the account to solve a capacity shortage. OCI is not a prerequisite for Stage 2 or for core-course completion.

## OCI ₹0 safeguards and limits

Oracle distinguishes the Free Trial from Always Free. Keep the account on the non-upgraded Free Tier. Do not use trial credits to justify a resource outside Always Free. Oracle says Always Free compute must use the tenancy's home region. The published A1 allowance for a free tenancy is equivalent to 2 OCPUs and 12 GB RAM, with 1,500 OCPU-hours and 9,000 GB-hours per month. The published combined boot and block volume allowance is 200 GB. These are shared limits. Capacity can still be unavailable, and Oracle may reclaim an idle instance. See the [Free Tier guide](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier.htm) and [Always Free resource guide](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm).

Before any future deployment, inspect every planned compute, network, storage, backup, image, and registry resource. Confirm its current Always Free eligibility in the target tenancy and region. Check the full Terraform plan, but do not treat the plan as proof of a ₹0 charge. Keep an approved resource inventory. [Budget alerts](https://docs.oracle.com/en-us/iaas/Content/Billing/Tasks/create-budget.htm) are warnings, not a spending stop. Oracle says an [Always Free billing view](https://docs.oracle.com/en-us/iaas/Content/GSG/Concepts/console_topic-AccountCenter-Billing.htm) may show no usage information. Do not depend on that view alone.

Do not deploy, resize, delete, or upgrade OCI resources under this design record. Preserve backups outside the VM because free compute may be reclaimed. An OCI exercise needs its own approval and current cost review.

## Unresolved decisions

- Does an OCI account exist? What are its account type and home region?
- Which Always Free limits and resources are available in that tenancy now?
- Can one eligible ARM64 VM run the selected application and K3s components with usable capacity?
- Do the required container images and tools support ARM64?
- How will the remote cluster receive images and secure access without an unverified billable service?
- Which single OCI Dev exercise gives enough learning value to justify a second environment?
- Where will future OCI Terraform state and its backup live outside the VM?

Resolve these questions before an implementation task. This document changes no learning checkpoint, Terraform state, cluster, or cloud account.
