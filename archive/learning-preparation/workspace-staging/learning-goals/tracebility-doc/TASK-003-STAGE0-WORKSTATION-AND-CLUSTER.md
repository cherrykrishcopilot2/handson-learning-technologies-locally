# TASK: 003 - Stage 0 workstation and cluster readiness

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

Request: start Stage 0 in [LEARNING_PLAN.md](<../../../../../Goal/LEARNING_PLAN.md>), following continuous task documentation. The user required [private repository creation](TASK-002-CREATE-PRIVATE-LEARNING-REPOSITORY.md) first; that prerequisite is complete.

Stage 0 covers workstation tools, the existing cluster, explicit command targeting and readiness. Its checkpoint is being able to explain the selected cluster and demonstrate Ready node/system Pods. Terraform, application deployments and platform-component installation belong to later stages.

### Core concepts

- **Docker client:** the command-line tool that asks the Docker daemon to manage containers.
- **Docker daemon:** the service managing host containers. Here Docker Desktop supplies Linux-container capacity.
- **Minikube driver:** how Minikube creates its node environment; the existing profile uses Docker containers.
- **Container runtime:** software inside the node that runs Kubernetes workload containers; this profile uses containerd. The Docker driver and node runtime are separate roles.
- **Kubeconfig/context:** client configuration and a named selection of cluster, identity and default namespace. Use `--context=minikube` to target this lab explicitly.
- **Namespace:** a scope for many Kubernetes resources, such as Pods and Services; it is not a separate cluster.

Think of the workstation as a building: Docker hosts the lab room, Minikube organizes it, containerd runs equipment inside it, and the context identifies the room your commands address.

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), private, branch `main`, initial verified commit `bc8fc4045af84dd0e9b39b002195b01f2ad10a63`.

Selected existing profile/context: `minikube`. It is the only listed profile and kubecontext. Preserve its existing allocation and workloads. No delete, rebuild or version change is selected for Stage 0.

| Item | Observed before startup |
| --- | --- |
| Docker client / server | 29.8.2 / 29.8.2 |
| Docker daemon | Linux; 14 CPUs; 7,720,701,952 bytes total memory (capacity, not free memory) |
| Minikube | v1.39.0 |
| Profile | minikube; Docker driver; 3 CPUs; 3072 MiB RAM; containerd runtime |
| Configured Kubernetes | v1.37.0; live server version not verified yet |
| kubectl client | v1.36.1 |
| Current context | minikube; namespace default |
| Host / kubelet / API server | Stopped |

## Execution

**Observed:** reviewed the Stage 0 requirements; found the required commands; queried local Docker, Minikube profile/status and kubeconfig. These checks did not query any remote/cloud cluster. Minikube reports the existing profile stopped, so workload readiness is not established.

**Observed startup and verification:** started the existing profile with `minikube start --profile=minikube`. Minikube reused the Docker driver, retained Kubernetes v1.37.0 and its existing 3-CPU/3072-MiB allocation, and reported host/kubelet/API server Running and kubeconfig Configured. The live node uses containerd 2.3.4. Explicit-context readiness checks passed for `node/minikube` and all eight `kube-system` Pods.

The existing namespaces are `arc-runners`, `arc-systems`, `default`, `kube-node-lease`, `kube-public`, `kube-system` and `observability`. Inventoried workloads without applying, deleting or changing any manifests. Initial startup snapshots showed several Pods Running but not yet Ready; the later core readiness wait succeeded. Existing Grafana, OpenTelemetry collector and Prometheus Pods subsequently reported 1/1 Running.

**Existing workload limitations:** the ARC controller Pod `arc-gha-rs-controller-5c588d9ff4-nmgnb` reported 0/1 Error and listener `cherry-local-5c548b9f-listener` reported 0/1 Unknown at the final snapshot. They are retained existing workloads, not newly installed course components. They were not repaired by this task, and core readiness does not imply their health.

**Resource observations:** before startup, Windows reported approximately 14.86 GiB total RAM and 1.21 GiB free. After startup Docker reported the minikube container using approximately 1.465 GiB of its 3-GiB limit, with 19.72% CPU in a single sample. These are snapshots, not capacity guarantees. Do not increase allocations or install later stacks without reassessing memory.

**Failure/recovery exercise:** the read-only command targeting `stage0-nonexistent-lab-context` returned exit 1 with `context was not found`. Retried with explicit `--context=minikube`; `get nodes` succeeded and showed minikube Ready. The current kubecontext remained minikube. This demonstrates a client targeting error rather than a broken cluster.

### Repeat and explain the checks

These PowerShell-compatible commands were executed against this local profile:

```powershell
# Confirm lifecycle services for the selected local profile.
minikube status --profile=minikube

# Target the lab explicitly and inspect the node and core workloads.
kubectl --context=minikube get nodes -o wide
kubectl --context=minikube -n kube-system get pods

# A nonexistent context fails locally; it changes no cluster resources.
kubectl --context=stage0-nonexistent-lab-context get nodes

# Recover by selecting the known local context.
kubectl --context=minikube get nodes
```

Observed results: profile services Running; node minikube Ready; eight core Pods Ready; nonexistent-context command rejected; correct-context command succeeded.

Learner checkpoint, not yet independently demonstrated: explain why Docker is the driver while containerd is the node runtime, identify the explicit context and namespace for a command, distinguish Running from Ready, and reproduce the context-error/recovery exercise. Installation or successful agent execution alone does not establish that learning checkpoint.

## Results

Status: Runtime checks complete for workstation inventory, existing-profile startup, node/core readiness and context-error recovery. The learner explanation checkpoint remains pending; existing ARC workload failures remain unresolved. The cluster is left running. No Terraform resources, application manifests, Helm releases or GitOps components were installed by Stage 0.

### Handover

- Starting point: `main`, this record, the learning plan and existing `minikube` profile. Repository setup is complete.
- Remaining work: complete the learner explanation checkpoint before progressing to Terraform. Reassess memory for later components. Investigate the existing ARC failures only as a separately scoped request.
- Acceptance: node/core readiness and safe context recovery were verified; the learner must still explain the driver/runtime/context distinctions. Do not equate this with all existing workloads being healthy.
- Authorization/dependencies: Stage 0 execution and repository publication were user-requested and required tool approvals outside the active sandbox. Stage 1 is planned in the course but was not executed here.

### Follow-up: 2026-10-11

The user moved the plan into `Goal`. [Stage 0 checklist](<../../../../../Goal/STAGE-00-WORKSTATION-AND-CLUSTER.md>) now tracks the runtime evidence and pending learner checkpoint. Task 004 adds the stage goal structure; it performs no further cluster operations.

Next task: 004 - Add stage goals and checklists.
