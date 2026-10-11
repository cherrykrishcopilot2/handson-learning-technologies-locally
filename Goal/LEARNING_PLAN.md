# Local Minikube hands-on learning plan

Date: 11 October 2026. Status: planning only; no cluster start, installation, Terraform apply, or Kubernetes deployment was performed for this review.

## Progress tracking

The review above is the original planning snapshot. Current learning progress is tracked in [stage goals](<0) goals.md>) and the [task index](<../tracebility-doc/0) task.md>). Stage 0 runtime checks were completed on 2026-10-11; its learner checkpoint remains open. See [Task 003](../tracebility-doc/TASK-003-STAGE0-WORKSTATION-AND-CLUSTER.md).

## Selected application placement (2026-10-11)

The user selected application workloads inside Minikube and LocalStack outside the cluster in Docker. Read [Application Architecture Teacher](<Application Architecture Teacher.md>) and [Task 013](../tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md) for the technology table, connections and ownership. This decision updates the application direction; the original planning observations below remain dated history. Existing stage IDs and open learner checkpoints remain unchanged. LocalStack setup passed in Task 012; application Pod connectivity and deployment remain planned.

## Goal

Build a small local platform that teaches the workflow in the supplied order-portal notes: infrastructure configuration, containers, Kubernetes, GitOps, routing, identity, certificates, and operations. Start with one frontend and one backend. Expand only after their behavior is understood.

At the end, we should be able to explain and demonstrate:

- How Terraform and Terragrunt create resources and track their lifecycle.
- How an image becomes a running Pod behind a Service.
- How Kustomize renders environment configuration and Argo CD reconciles Git.
- How Istio routes a browser request and splits traffic between versions.
- How Keycloak login, API authorization, PostgreSQL persistence, and gateway TLS fit together.
- How to diagnose failures and recover through a controlled change.

## What the review establishes

The supplied material contains architecture notes, reconstructed KT/screenshot discussions, a consolidated knowledge base, a previous progressive learning plan, and a starter ZIP. It does not contain the complete enterprise application repositories. Some documented details conflict across snapshots; we will use them to understand patterns rather than assume they describe current deployed state.

The ZIP contains **41 files**. Its complete source was inspected. It provides a static HTML/nginx frontend, a small Python HTTP backend, Dockerfiles, Kubernetes bases, Kustomize overlays, an Argo CD Application, Istio routing and canary manifests, a Terraform/Terragrunt **Kind** module, scripts, and guides. It has no Keycloak/PostgreSQL implementation, CI workflows, LocalStack implementation, TLS exercise, or observability stack. The backend only implements health and hello endpoints; it has no database, authentication, or AWS integration yet.

Read-only workstation checks found:

| Item | Observed state |
|---|---|
| Host | Windows; 14 logical processors; approximately 14.9 GiB system RAM |
| Docker | Server 29.8.2; Linux containers; approximately 7.2 GiB daemon memory |
| WSL | Ubuntu installed as WSL2 and stopped; Docker Desktop WSL2 distribution running |
| Existing cluster | `minikube` profile; Docker driver; containerd runtime; one node; stopped |
| Profile allocation | 3 CPUs and 3072 MiB RAM |
| Versions | Minikube 1.39.0; configured Kubernetes 1.37.0; kubectl 1.36.1; Helm 3.22.0 |
| IaC tools | Terraform and Terragrunt were not found on the current PowerShell PATH; installation elsewhere has not been ruled out |

The stopped cluster has not been queried for workloads or health. Its name and existing tool locations suggest previous lab use, so inventory it before deciding whether to reuse it. Do not delete it to make room for this course.

## Working approach

Use native Windows PowerShell initially because Docker, Minikube, kubectl, and Helm are already available there. Adapt the ZIP's Bash scripts when implementation begins. If we later choose WSL for all work, verify its separate tool installations, kubeconfig, and Docker integration first. Do not casually switch between Windows and WSL contexts or Terraform state directories.

Keep one active Minikube cluster during the core course. The current 3 GiB allocation is a reasonable starting point for the small application and IaC exercises, subject to actual usage. Reassess a 4–6 GiB cluster allocation before adding Argo CD and Istio. Those are planning budgets, not measured stack requirements. The README's 8 GiB suggestion exceeds the current Docker daemon memory. Run identity, observability, and AWS emulator exercises in separate sessions if memory becomes tight.

Choose a compatible, pinned version set at the installation stage. The current [Argo CD installation matrix](https://argo-cd.readthedocs.io/en/stable/operator-manual/installation/) lists Kubernetes up through 1.36 for Argo CD 3.5; the [Istio support matrix](https://istio.io/latest/docs/releases/supported-releases/) includes Kubernetes 1.37 for Istio 1.31. That does not establish Argo CD support for the existing 1.37 cluster. Resolve the common tested range before installing; do not silently rebuild the existing profile.

## The learning cycle

Each session lasts roughly 60–90 minutes, adjusted to the topic:

1. **Understand:** explain the component, what it owns, and its input/output.
2. **Predict:** write down what should happen before running a command.
3. **Build:** make one small change and observe it.
4. **Break:** introduce a reversible fault in our own lab resource.
5. **Diagnose and recover:** use evidence to identify the cause and undo the fault.
6. **Record:** capture the actual result, useful commands, and explanation in the progressive log.

Advance when the checkpoint can be demonstrated and explained without copying the instructions. Each stage should be a small commit; a PR is useful once a personal repository is connected. Installation alone is not a completed learning stage.

## Ordered course

| Stage | Learn first | Hands-on implementation | Failure/recovery exercise | Completion checkpoint |
|---|---|---|---|---|
| **0. Workstation and cluster** | Docker client/daemon; driver versus runtime; kubeconfig/context; namespace; CPU/RAM | Inventory existing profile; verify tools; start the chosen profile when implementation is authorized; record versions | Diagnose a deliberately wrong context or stopped-cluster connection | Explain which cluster every command targets; node and system Pods ready |
| **1. Terraform fundamentals** | Provider, resource, variable, output, state; init/plan/apply/destroy | Use the Kubernetes provider with an explicit local context to create a dedicated `platform-iac-lab` namespace | Alter a harmless namespace label outside Terraform; inspect drift and restore it | Explain plan and state; create and destroy only the sandbox namespace |
| **2. Terragrunt fundamentals** | Reusable modules; root/common/context/env/project HCL; includes; inputs; local backend; dependencies | Recreate the namespace through a reusable module and Terragrunt unit; later add a separate ConfigMap unit using its namespace output | Change an input; observe the plan; diagnose a bad module path | Explain where each value comes from and where each unit's state lives |
| **3. Docker and Kubernetes apps** | Image/tag versus container; Pod, Deployment, ReplicaSet, Service, DNS; probes; requests/limits | Build/load the ZIP's frontend and backend into Minikube; deploy the base manually; access each Service by port-forward | Bad image tag; Service selector mismatch; failing readiness probe | Backend `/hello` works; explain how port 80 reaches container port 8080; diagnose each failure |
| **4. Kustomize and configuration** | Base/overlay; image changes; patches; ConfigMap/Secret; rollout behavior | Render dev and a second lab overlay; modify replicas and configuration; use dummy secrets only | Invalid resource path; configuration changed but existing process still uses old environment | Explain rendered YAML and when Pod recreation is required |
| **5. Helm basics** | Chart, release, values; render versus install; upgrade/rollback | Render a small chart locally, then install a pinned disposable release in a separate namespace | Bad values or unavailable image; inspect rendered resources and recover | Explain how values become Kubernetes objects and demonstrate release cleanup |
| **6. Argo CD and GitOps** | Application source/path/revision/destination; AppProject; diff, sync, health; manual/auto-sync; prune/self-heal | Install non-HA Argo CD with UI; connect a personal lab repo; adopt the app manifests; begin with manual sync | Unpushed change; wrong path; direct replica drift; revert a Git change | Git change reaches the cluster; explain Synced versus Healthy; show reconciliation and recovery |
| **7. Istio and traffic** | Sidecar/control plane; Gateway versus VirtualService; rewrite; DestinationRule subsets; weighted routes | Install pinned Istio; declare namespace injection; recreate app Pods; route `/` to frontend and `/api/` to backend; add ZIP canary | Wrong route/subset; 404/503; missing sidecar | Browser button works through ingress; healthy v1/v2 routes; sample trends toward 90/10 with failures counted |
| **8. Identity and persistence** | Keycloak realm/client/user/role; OIDC; authentication versus authorization; StatefulSet, PVC, PostgreSQL | Add one Keycloak instance and PostgreSQL; integrate a small API token check and role-protected endpoint; then browser login | Wrong redirect URI; missing role; database unavailable; restart a DB Pod while retaining its PVC | Demonstrate login, valid/invalid-token behavior, role denial, and durable data after Pod recreation |
| **9. TLS and operations** | Certificate SAN/hostname; gateway credential namespace; TLS versus mesh mTLS; RBAC; logs/events/metrics; NetworkPolicy | Add a local-only hostname/certificate and TLS Secret; practice certificate replacement; add targeted RBAC and an enforced policy; introduce metrics and dashboard only as needed | Wrong certificate hostname; denied connection; excessive resource request; certificate replacement | Explain the HTTPS path; prove policy denial and allowed traffic; recover from a rollout/resource issue |
| **10. Optional cloud and enterprise extensions** | AWS API emulation; provider endpoints; CI image promotion; multi-node scheduling; hub/spoke; ARC | Select one extension at a time: LocalStack S3/SQS with Terraform, personal CI, node labels/taints, ApplicationSets, or ARC | Wrong local endpoint; stale image reference; unschedulable Pod; disconnected deployment destination | Show one complete integration and explain which parts are local analogies |

Stages 0–7 are the core course. Expect roughly 10–14 sessions, allowing extra time for troubleshooting. Stages 8–10 are separate extensions and may each require several sessions. The sequence matters more than finishing on a fixed date.

## Ownership boundaries

| Owner | Resources in this plan |
|---|---|
| Minikube CLI | Cluster lifecycle |
| Terraform/Terragrunt | `platform-iac-lab` namespace and separate IaC sandbox resources; optional emulator resources later |
| Manual kubectl, initially | App resources while learning Kubernetes and Kustomize |
| Argo CD, after adoption | App namespace, Deployments, Services, app ConfigMaps/ServiceAccounts, and declared Istio routes |
| One documented installer per component | Argo CD, Istio, and other platform components; decide ownership before bringing their installation under GitOps |

Do not let Terraform and Argo CD manage the same namespace or ConfigMap. Keeping the first Terraform namespace separate avoids conflict with the ZIP's `order-processing-lab` Namespace manifest and prevents a Terraform sandbox destroy from deleting the application platform.

Argo CD does not build images. Initially, Docker builds them and Minikube loads them. Later, CI builds immutable tags and publishes to a registry the cluster can reach; Git then references that image. A hosted GitHub runner cannot directly access laptop Minikube unless a deliberate connectivity/runner design is added.

## How the project maps to the local lab

| Pattern in the supplied project notes | Local learning implementation | Boundary to understand |
|---|---|---|
| AKS and node pools | Single-node Minikube first; multi-node labels/taints later | AKS upgrades, managed pools, private networking, and Azure identities remain cloud-specific |
| ACR | Local image build/load first; reachable registry later | Local images are not automatically portable to another cluster |
| Terraform Azure modules + Terragrunt | Kubernetes namespace/ConfigMap modules with the same HCL composition ideas | The provider and resources change; the configuration/state concepts transfer |
| React MFEs and Python APIs | ZIP static frontend + Python hello service first | Add framework/app complexity after deployment fundamentals; real enterprise app sources are absent |
| Kustomize + Argo CD | Real tools on Minikube | Start with one Application before AppProjects/ApplicationSets/hub-spoke |
| AKS-managed Istio ingress | Open-source Istio with local port-forward access | Azure gateway selectors and internal load-balancer annotations cannot be copied unchanged |
| Keycloak + managed PostgreSQL | Keycloak + local PostgreSQL/PVC | Single-instance learning deployment does not reproduce database HA |
| Key Vault secrets and certificate workflow | Dummy Secrets + local TLS certificate first | App secret delivery through CSI and gateway certificate delivery through a workflow are distinct paths |
| CI validation and promotion | Render validation, policy checks, build/tag/update Git later | Reusable company workflows and corporate runners are not in the ZIP |

LocalStack is an optional **AWS** exercise, rather than an Azure Key Vault/AKS emulator. Its [current auth documentation](https://docs.localstack.cloud/aws/getting-started/auth-token/) requires a token; [service/licensing coverage](https://docs.localstack.cloud/aws/licensing/) and [Kubernetes limitations](https://docs.localstack.cloud/aws/customization/kubernetes/) must be checked for the selected exercise. AWS emulation is not a prerequisite for learning Terraform.

## Required ZIP adaptations when implementation begins

1. Preserve the original ZIP and create a separate Minikube working variant.
2. Replace Kind provisioning with Minikube CLI lifecycle; replace the Kind IaC module with the dedicated Kubernetes sandbox module.
3. Replace `kind load docker-image` with explicit-profile [Minikube image loading](https://minikube.sigs.k8s.io/docs/commands/image/), or build directly inside the profile. Retain `IfNotPresent` for local images; use new image tags for code changes.
4. Make scripts suitable for PowerShell, fail on missing prerequisites, and target the chosen context explicitly. Install tools needed for the current stage only.
5. Pin installer references, images, and providers. Preserve appropriate Terraform provider lock files; the ZIP currently ignores `.terraform.lock.hcl`. Keep state and credential material excluded.
6. Replace the placeholder Argo `repoURL` with a real lab repository. Decide whether the standalone Application is reapplied manually when its overlay path changes or later managed by a parent Application. Committing an unmanaged Application definition alone does not update the cluster's Application object.
7. Declare sidecar injection through the app namespace manifests when GitOps adopts them. Wait for all relevant Argo and Istio components, not just the Argo server Deployment.
8. Treat the starter canary as a routing experiment: v2 uses the same image with `APP_VERSION=v2`. Add a genuinely different image only in a later release exercise. Count failed traffic samples; the ZIP script currently suppresses curl failures.
9. Add identity, persistence, TLS, metrics, policy enforcement, and CI as individual stages rather than install them all at bootstrap.

The ZIP frontend's API button only works once the Istio rewrite sends `/api/hello` to backend `/hello`. Before the mesh stage, test the backend directly. This is expected behavior, not a broken frontend deployment.

## First implementation slice

When we move from this plan to implementation, handle only Stage 0 and the first part of Stage 1:

- Inventory the stopped cluster and select the profile/context.
- Locate or install a compatible Terraform/Terragrunt pair, recording exact versions.
- Create the Kubernetes namespace module, explicit-context provider configuration, local state rules, and a short exercise guide.
- Start the selected cluster, run the plan, explain the proposed resource, and complete the namespace lifecycle exercise.
- Record actual results before adding Terragrunt composition or app workloads.

The first visible outcome should be a namespace we can create, inspect, change, and remove while explaining every step. Argo CD, Istio, Keycloak, and LocalStack come after that foundation.

## Source pointers

- `Knowledge_base/ke-platform-project-knowledge-base.md`: project synthesis, source caveats, ownership, sections 18 and 20 on the local lab and conflicting snapshots.
- `Knowledge_base/Progressive.md`: previous Minikube/LocalStack proposal; it remains a historical planning record, not proof of deployment.
- `Knowledge_base/Terraform setup Terragrunt file.txt`: HCL hierarchy, reusable modules, and infrastructure responsibilities.
- `Knowledge_base/Argocdsetup.txt`: Argo bootstrap, projects, Applications/ApplicationSets, hub/spoke.
- `Knowledge_base/Githubworkflow setup in modgitops.txt`: validation gates, promotion, and security workflows.
- `Knowledge_base/KT Chat conversation.txt`, `KT CHAT whole.txt`, and `2nd KT video+ portal images.txt`: application/Kubernetes/identity and node-pool notes.
- `Knowledge_base/Cluster aks-platform-nonprod-westus.txt`, `Readme.txt`, and `Current system knowledge graph(16-9-26).txt`: routing, TLS/certificate delivery, and system map.
- `Knowledge_base/README.md` and `order-processing-local-platform.zip`: actual starter design and implementation reviewed here.
