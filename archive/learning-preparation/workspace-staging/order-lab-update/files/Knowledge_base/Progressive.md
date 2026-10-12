# TASK: Learning: terragrunt, kubernetes,argocd,service mesh by creating locally

> **Progressive task log** | Created: 10 October 2026 (Asia/Kolkata) | Status: Planning and local implementation guide prepared | Preferred filename: `Progressive.md` (explicitly requested)
>
> This is the primary, continuously maintained source of truth for this conversation. Entries distinguish source review, research, proposed plans, and actual execution. Update this same file after each meaningful learning or implementation milestone.

## Understanding

### Objective

Create a hands-on, fundamentals-first local platform engineering learning environment on Windows + WSL2 + Docker Desktop. Learn the relationship among Docker, Minikube (Kubernetes), Terraform, Terragrunt, Kustomize, Helm, Argo CD, Istio service mesh, and a local emulator of selected AWS services using LocalStack. Later compare concepts with the user's Azure AKS work architecture, without copying employer source code, credentials, or proprietary values.

### User requirements and decisions

- **10 Oct 2026:** User approved creation of a progressive `.md` task file and explicitly named it `Progressive.md`.
- **10 Oct 2026:** User asked to explore LocalStack running on or alongside **Minikube**, covering AWS, Kubernetes, Terraform/Terragrunt, Argo CD and service mesh through hands-on work from fundamentals.
- Preserve user's supplied conversation heading exactly: `Learning: terragrunt, kubernetes,argocd,service mesh by creating locally`.
- Make learning incremental, explain concepts before commands, show expected outputs and failure cases, use local reproducible experiments, and close implementation plans using UIER (Understanding, Implementation, Execution, Results).
- **Existing baseline:** Earlier generated `/mnt/data/order-processing-local-platform.zip` and its `README.md` were inspected. This 41-file starter targets a Terraform-managed **Kind** cluster, with two example apps, Kustomize overlays, Argo CD, and Istio. It does *not* implement Minikube or LocalStack. Therefore the starter must not be misrepresented as a finished Minikube/LocalStack lab.
- **Proposed architecture choice, pending user trial:** Make Minikube the primary learning cluster; run a basic LocalStack container in Docker first, then try deploying LocalStack inside Minikube with Helm. Run only one Kubernetes cluster (Kind **or** Minikube) at a time on resource-constrained machines. Keep the earlier Kind variant as an optional alternative and reference.

### Mental models

| Component | Main job | Analogy |
|---|---|---|
| Docker | Package and run containers | Shipping container |
| Minikube | Local Kubernetes cluster | A miniature container port |
| Kubernetes | Schedule and maintain application workloads | Port operations team |
| Terraform | Declare desired infrastructure | Construction blueprint |
| Terragrunt | Reuse Terraform modules and environment configuration | Blueprint organizer |
| Helm | Install configurable packaged Kubernetes applications | Application installer |
| Kustomize | Assemble base + environment-specific manifest overlays | Configuration layering |
| Argo CD | Reconcile Kubernetes desired state from Git | Blueprint inspector and operator |
| Istio | Govern application connectivity and traffic | Traffic controller |
| LocalStack | Emulate **selected** AWS service APIs | AWS practice simulator (not AWS itself) |

**Important separation:** Minikube is a real local Kubernetes cluster; LocalStack is an AWS API emulator; LocalStack does **not** transform Minikube into an EKS cluster. Terraform/Terragrunt can configure Minikube-targeted infrastructure and, separately, AWS-style resources against LocalStack. Istio and Argo CD manage different aspects of the same running workloads.

### Research verified on 10 Oct 2026

1. Current LocalStack for AWS releases from **2026.03.0 onward require an authentication token**. The old unauthenticated Community assumption is outdated. A free **Hobby** plan exists for *non-commercial personal learning*. Research: https://blog.localstack.cloud/localstack-for-aws-release-2026-03-0/ and https://docs.localstack.cloud/aws/getting-started/auth-token/
2. Official LocalStack plan matrix lists **S3, SQS, and DynamoDB** in Hobby, but lists **local state persistence as unavailable in Hobby**. Expect data loss when recreating instances; use Terraform and scripts to reseed. https://docs.localstack.cloud/aws/licensing/
3. Official LocalStack Kubernetes docs support **Helm**, the **Operator**, or hand-maintained Kubernetes YAML. Helm charts work with AWS emulator under available licenses, but **official Kubernetes integration support and dynamic service-created Pods** require Enterprise or a Kubernetes Pack add-on. Do not promise full Lambda/EKS/ECS emulation in a free in-cluster Pod. https://docs.localstack.cloud/aws/customization/kubernetes/ and https://docs.localstack.cloud/aws/customization/kubernetes/deploy-helm-chart/
4. The LocalStack Kubernetes documentation explicitly lists **EKS, CodeBuild, SageMaker and Bedrock** as unsupported when LocalStack itself runs within a Kubernetes Pod, and has other service limitations. https://docs.localstack.cloud/aws/customization/kubernetes/limitations/
5. Minikube Docker driver supports Docker Desktop with WSL integration. On WSL2, a Minikube node IP may not be reachable from the Windows host: use **kubectl port-forward**, `minikube service --url`, or `minikube tunnel` as appropriate. https://minikube.sigs.k8s.io/docs/tutorials/wsl_docker_driver/
6. Current official LocalStack Terraform guidance recommends `lstk terraform` for automated endpoint overrides; legacy `tflocal` is deprecated but available. Learning explicit endpoint configuration first is educational, especially when combining with Terragrunt. https://docs.localstack.cloud/aws/connecting/infrastructure-as-code/terraform/
7. LocalStack is a simulator, not perfect AWS parity. Its token is sensitive; never commit it or paste it into a public repository.

## Implementation

### Option comparison and recommendation

| Option | Topology | Advantages | Trade-offs | Decision |
|---|---|---|---|---|
| **A. LocalStack Docker + Minikube** | Two separate containers/platforms within Docker Desktop | Easy AWS CLI debugging and endpoint tests; avoids complexities of in-cluster LocalStack capabilities | Need correct Minikube Pod-to-host/network routing | **Best first exercise** |
| **B. LocalStack Helm chart in Minikube** | LocalStack Pod/Service in a dedicated namespace | Teaches Helm, namespace, DNS, Service discovery, readiness, port-forwarding, limits | Auth token and tier restrictions; advanced native Kubernetes execution not on Hobby | **Second exercise** |
| **C. LocalStack Kubernetes Operator** | Extra in-cluster controller + LocalStack custom resources | Teaches operator/controller pattern | Unnecessary complexity and license/feature limitations for first-time learning | Later, if entitled |
| **D. Standalone services** | E.g., DynamoDB Local + ElasticMQ + S3-compatible storage | More narrowly focused without requiring a LocalStack setup | No single AWS-like consolidated emulator; not always API-equivalent | Fallback / focused labs |
| **E. Existing Kind starter** | Terraform manages Kind nodes with `tehcyx/kind` provider | Already packaged in previous chat; excellent reproducible IaC practice | Not Minikube; Kind Terraform module cannot be reused unchanged to provision Minikube | Retain as optional variant |

### Target practical architecture

```text
Windows laptop
└── WSL2 Ubuntu + Docker Desktop (Linux containers)
    ├── Git repository: order-processing-lab (desired state)
    ├── Terraform + Terragrunt running in WSL
    │    ├── local Kubernetes lab configuration (separate from Kind module)
    │    └── aws-sandbox/ Terraform AWS provider => LocalStack endpoint
    ├── Minikube: profile order-processing-lab
    │    ├── argocd namespace: Application + reconciliation
    │    ├── istio-system namespace: Istio control plane + ingress gateway
    │    ├── order-processing-lab namespace: frontend, backend, workers
    │    └── localstack namespace: optional Helm-based LocalStack instance
    └── [Option A] LocalStack Docker container outside Minikube
         └── :4566 => S3, SQS, DynamoDB API emulation

Runtime traffic:
Browser -> Istio Gateway -> frontend Service -> frontend Pod
                                  -> backend Service -> backend Pod
                                                        -> LocalStack S3/SQS/DynamoDB

GitOps control traffic:
Git repository -> Argo CD -> Kubernetes API -> Deployments/Services/Istio resources

Infrastructure control traffic:
Terragrunt -> Terraform AWS provider -> LocalStack API (host endpoint)
```

**Endpoint rule:** From a WSL terminal with an active LocalStack `kubectl port-forward`, use `http://127.0.0.1:4566`. From a Pod in the same Minikube cluster in Option B, use `http://localstack.localstack.svc.cluster.local:4566` (verify Service name after Helm installation). `localhost` in a Pod refers to that Pod, **not** to WSL/Windows or other Pods. For Option A, determine the working Pod-to-host gateway for the actual Docker Desktop/Minikube setup; don't assume host.docker.internal resolves everywhere.

### Fundamentals-first course roadmap

- [ ] **F0. Workstation fundamentals:** Docker daemon vs CLI, WSL integration, CPU/RAM/storage, network and ports; check actual binaries and versions.
- [ ] **F1. Kubernetes fundamentals:** Minikube cluster, `kubectl` contexts, namespace, Pod, Deployment, ReplicaSet, ClusterIP Service, CoreDNS, logs, probes, rollout.
- [ ] **F2. Containers + applications:** Build frontend/backend images, load images into Minikube, deploy with plain YAML; debug `ImagePullBackOff` and Service selectors.
- [ ] **F3. Configuration:** `ConfigMap`, `Secret` for dummy lab data only, ServiceAccounts, Kustomize base/dev overlay, Helm templating. Learn why Kubernetes Secrets are not inherently a secret-management solution.
- [ ] **F4. Local AWS fundamentals:** AWS CLI request, region, endpoint and dummy credentials; LocalStack Docker, S3 bucket, SQS queue, DynamoDB table; compare these to Azure Blob/Queues/Cosmos DB.
- [ ] **F5. IaC:** Terraform `provider`, `resource`, `variable`, `output`, state, init/plan/apply/destroy; Terragrunt hierarchy and reusable modules for LocalStack-backed AWS-style resources. Never accidentally point a fake-credentials lab at real AWS.
- [ ] **F6. Minikube + LocalStack Helm:** `namespace`, Helm chart, token Secret, Service DNS, port-forward, app-to-emulator connectivity, license limits.
- [ ] **F7. Argo CD:** Install, Git repo, Application, AppProject, automated or manual sync, self-heal/prune, drift, app-of-apps (later), rollback from Git.
- [ ] **F8. Istio:** Gateway, VirtualService, traffic management, sidecar injection, DestinationRule/subsets, 90/10 canary, mTLS and authorization policies.
- [ ] **F9. Advanced operations:** CNI/network-policy enforcement, HPA, PDB, Prometheus/Grafana, resilience experiments, AWS-local error injection and cleanup.

### Stage F0/F1: WSL and Minikube foundation (commands are planned, not executed)

**Host:** execute in WSL Ubuntu, not Windows PowerShell. Ensure Docker Desktop > Settings > Resources > WSL Integration is enabled.

```bash
docker version
docker info --format '{{.OSType}}'
minikube version
kubectl version --client
helm version --short
terraform version
terragrunt --version
aws --version
```

**Expected characteristics (example, not validated on user's computer):** Docker reports `linux` OS type; each installed CLI prints a version. If `command not found`, install that tool through its official platform-specific instructions.

```bash
minikube start --profile order-processing-lab --driver=docker --cpus=4 --memory=8192
kubectl config use-context order-processing-lab
kubectl get nodes
kubectl get namespaces
```

**Example successful output:**

```text
Switched to context "order-processing-lab".
NAME       STATUS   ROLES           AGE   VERSION
order-processing-lab  Ready    control-plane   ...   v1.xx.x
```

> A local single-node setup is intentional for basics. Suggested allocation: four CPUs and eight GiB *if available*. Running Istio, Argo CD, and LocalStack at once may require more memory (and Docker/WSL resources). On smaller machines, stop one layer before launching the next; no cluster has yet been started by the assistant.

### Stage F4: AWS API basics via LocalStack

**Prerequisite:** Register a LocalStack personal account, obtain a valid Hobby or other eligible token, and start the licensed emulator following its official installation instructions. Before proceeding, verify that `curl -fsS http://127.0.0.1:4566/_localstack/health` returns JSON. This guide does **not** assume unauthenticated Community LocalStack still runs in 2026.

Then in WSL use deliberately fake AWS credentials and pin every AWS command to the local endpoint:

```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_EC2_METADATA_DISABLED=true
export LOCALSTACK_URL=http://127.0.0.1:4566

aws --endpoint-url="$LOCALSTACK_URL" s3api create-bucket --bucket order-processing-lab-cli-bucket
aws --endpoint-url="$LOCALSTACK_URL" s3api list-buckets --query 'Buckets[].Name'
aws --endpoint-url="$LOCALSTACK_URL" sqs create-queue --queue-name order-processing-lab-cli-jobs
```

**Example expected result:**

```text
["order-processing-lab-cli-bucket"]
```

If an SDK, AWS CLI, or Terraform operation attempts a real AWS endpoint, stop and inspect the provider/endpoint/environment immediately. Never put a real AWS credential in the lab. S3/SQS/DynamoDB availability is plan-dependent; currently listed for Hobby as of research date.

### Stage F6: Install LocalStack in Minikube with Helm (Option B)

**Prerequisite:** Working Minikube cluster, Helm, eligible LocalStack token; advanced dynamic executor features are out of scope for a Hobby-only lab. Do not commit the token or Helm override secret to Git.

In WSL:

```bash
kubectl config use-context order-processing-lab
kubectl create namespace localstack
helm repo add localstack https://localstack.github.io/helm-charts
helm repo update

read -rsp 'LocalStack token: ' LOCALSTACK_AUTH_TOKEN; echo
kubectl -n localstack create secret generic localstack-license \
  --from-literal=token="$LOCALSTACK_AUTH_TOKEN"
unset LOCALSTACK_AUTH_TOKEN
```

**Expected output examples:**

```text
namespace/localstack created
secret/localstack-license created
```

Create `localstack-values.yaml` locally in a folder excluded from Git if containing sensitive configuration (the example below contains **no token value**):

```yaml
image:
  repository: localstack/localstack

extraEnvVars:
  - name: LOCALSTACK_AUTH_TOKEN
    valueFrom:
      secretKeyRef:
        name: localstack-license
        key: token

persistence:
  enabled: false

resources:
  requests:
    cpu: 250m
    memory: 512Mi
  limits:
    cpu: '2'
    memory: 2Gi
```

Then:

```bash
helm upgrade --install localstack localstack/localstack \
  --namespace localstack \
  -f localstack-values.yaml

kubectl -n localstack get pods,svc
kubectl -n localstack rollout status deployment/localstack
kubectl -n localstack port-forward svc/localstack 4566:4566
```

**Example expected state (not run):**

```text
NAME                          READY   STATUS    RESTARTS
pod/localstack-xxxxxxxx-xxx   1/1     Running   0

NAME                 TYPE        CLUSTER-IP      PORT(S)
service/localstack   ClusterIP   10.x.x.x        4566/TCP
```

The Deployment name is based on the upstream Helm chart; if `deployment/localstack` differs, inspect `kubectl -n localstack get deploy` and use the actual name. Keep the port-forward terminal running while executing the following in a **second WSL terminal**:

```bash
curl -fsS http://127.0.0.1:4566/_localstack/health
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
aws --endpoint-url=http://127.0.0.1:4566 s3api create-bucket \
  --bucket order-processing-lab-k8s-bucket
aws --endpoint-url=http://127.0.0.1:4566 s3api list-buckets \
  --query 'Buckets[].Name'
```

**Example expected CLI result:** `['order-processing-lab-k8s-bucket']` in textual display or JSON array depending on AWS CLI output format. Actual outputs depend on CLI config. To prove cluster-internal networking, run a separate short-lived Pod or backend application and query `http://localstack.localstack.svc.cluster.local:4566/_localstack/health` (a WSL port-forward is unnecessary for Pod-to-Service traffic).

**Troubleshooting:**

- `CrashLoopBackOff`: inspect `kubectl logs` and `kubectl describe pod`; confirm a valid activated license and image compatibility.
- `Pending`: inspect `kubectl describe pod`; check available CPU/RAM and taints.
- `Could not connect to endpoint URL`: verify `kubectl get svc -n localstack`, port-forward is still open, Minikube context, and whether request originated on the host or in a Pod.
- `AccessDenied` / feature not supported: inspect actual LocalStack plan service matrix and Kubernetes limitations before assuming it is a Kubernetes network fault.
- `NoSuchBucket`: seed AWS resources again; Hobby currently does not include local state persistence.
- `ImagePullBackOff`: check image name, local Docker networking, and chart event output.

### Stage F5: Terraform/Terragrunt design for AWS-style infrastructure

Proposed repo structure, separate from the Kind module in the existing ZIP:

```text
order-processing-lab/
├── apps/
│   ├── frontend/
│   └── backend/
├── k8s/
│   ├── base/
│   └── overlays/dev/
├── gitops/
│   └── argocd/
├── mesh/
│   └── istio/
├── helm/
│   └── localstack-values.yaml
├── iac/
│   ├── modules/
│   │   └── aws-sandbox/    # S3 / SQS / DynamoDB resources
│   └── live/local/
│       ├── context.hcl
│       ├── env.hcl
│       ├── project.hcl
│       ├── common.hcl
│       ├── root.hcl
│       └── aws-sandbox/terragrunt.hcl
└── scripts/
```

**Separation rule:** Minikube starts with its own CLI. A `tehcyx/kind` Terraform resource only manages **Kind** clusters and must not be presented as a Minikube provider. Terraform/Terragrunt remains valuable for provisioning AWS-like resources in LocalStack, independently of which Kubernetes cluster is used.

Initial Terraform module design (planned; no file created yet):

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    s3  = "http://127.0.0.1:4566"
    sqs = "http://127.0.0.1:4566"
  }
}

resource "aws_s3_bucket" "artifacts" {
  bucket = "order-processing-lab-tf-artifacts"
}

resource "aws_sqs_queue" "jobs" {
  name = "order-processing-lab-tf-jobs"
}
```

**Expected plan for an empty LocalStack instance:** `Plan: 2 to add, 0 to change, 0 to destroy.` Actual Terraform behavior/provider version must be validated when run. This example is deliberately host-side with the port-forward active. Never change the endpoint to real AWS without removing fake credentials and reviewing costs, permissions, and code first. Later, extract the endpoint into variables and make Terragrunt supply it rather than hardcoding it.

### Argo CD and Istio approach

1. Deploy example applications manually first, understand Pods and Services, then let Argo CD own them through a Git repo. Do not have both `kubectl apply` and Argo CD compete for ongoing ownership.
2. Learn the Argo CD Application source path and destination namespace. Compare auto-sync and manual sync. Use a Git commit for a change and inspect `OutOfSync`/`Synced`; then intentionally drift a harmless replica value and watch reconciliation when enabled.
3. Add Istio ingress after basic ClusterIP networking. Use `/` -> frontend and `/api/` -> backend. Next use sidecar injection, 90/10 canary, and mTLS. Note: the local open-source Istio addon is **not identical** to AKS-managed Istio service mesh.
4. Add DynamoDB-backed application features after S3, and introduce queue worker Pods later to learn asynchronous processing.

## Execution

### Chronological work log

**10 Oct 2026, initial conversation**

- **Observed:** Previous order-processing-lab Kind starter artifact is present at `/mnt/data/order-processing-local-platform.zip`, together with an extracted 41-file project and README.
- **Inspected:** `/mnt/data/order-processing-local-platform/README.md`; verified its stated setup is Windows/WSL2/Docker Desktop, Kind via Terraform/Terragrunt, app manifests, Kustomize, Argo CD, and Istio.
- **Not executed:** No Docker/Kind/Minikube/Terraform deployment is executed on the user's laptop by the assistant in this session.

**10 Oct 2026, current expansion request**

- **Decision from user:** Create one progressive log named `Progressive.md` and research LocalStack with Minikube.
- **Research performed:** Read official LocalStack 2026 licensing, auth token, service coverage, Kubernetes installation/limitations, and Terraform guidance; read official Minikube Docker/WSL2 driver guidance. External sources linked in this document.
- **Proposed:** Minikube as cluster; LocalStack Docker first, Helm in Minikube second; AWS Hobby services S3/SQS/DynamoDB; migrate only the necessary conceptual components of the previous Kind lab.
- **Created:** This `Progressive.md` task log in the conversation sandbox.
- **Not yet executed:** Minikube installation, LocalStack token activation, Helm deployment, actual AWS API emulator requests, application integration, Terraform plan/apply, Argo CD sync and Istio routing.

## Results

### Current state

- **Completed:** Reviewed existing project starter, compared deployment choices, verified relevant LocalStack product changes, drafted an end-to-end learning plan, concrete basic installation commands, sample AWS CLI calls, Terraform provider approach, troubleshooting checks, and expected outputs.
- **Not completed:** No real environment install or runtime validation on Cherry's Windows/WSL2 laptop has occurred.
- **Artifact:** `Progressive.md` is the primary progressive Markdown log; original `order-processing-local-platform.zip` remains the Kind-based starter, not the Minikube/LocalStack implementation.
- **Practical default:** Learn LocalStack in a standalone Docker container before in-cluster Helm. Use S3, SQS and DynamoDB first; do not rely on advanced AWS emulation or on local persistence in the free Hobby plan.

### Success / failure / edge cases to verify

| Scenario | What to observe | Status |
|---|---|---|
| Minikube boots | `kubectl get nodes` reports Ready | Planned |
| LocalStack license activates | Healthy API response on port 4566 | Planned |
| S3 bucket created | Bucket appears in local AWS CLI response | Planned |
| SQS queue created | Queue URL returned with local endpoint | Planned |
| Terraform applies | Two emulated resources appear; state is local | Planned |
| Backend accesses emulator | App Pod reaches LocalStack Service DNS | Planned |
| Argo CD sync | App becomes Synced and Healthy | Planned |
| Istio traffic split | Large sample trends toward 90% v1 / 10% v2 | Planned |
| Invalid auth token | LocalStack logs show activation failure | Planned |
| Port-forward stopped | Host CLI loses local access but in-cluster Service can still work | Planned |
| Insufficient memory | Pod Pending / eviction; adjust resources or sequence lab | Planned |

## Next Task

1. Run prerequisite checks in WSL Ubuntu and capture versions and `docker info` output. Use those outputs to determine whether all components can run simultaneously.
2. Bring up **one** named Minikube profile and verify nodes, Pods, and Service DNS.
3. Obtain a LocalStack Hobby token privately, start standalone LocalStack, and run the S3/SQS smoke test; record actual outputs and any licensing limitations.
4. Install LocalStack via Helm into a dedicated namespace and verify host-to-Service and Pod-to-Service networking.
5. Refactor the prior Kind starter into a **separate Minikube variant**, and create real Terraform/Terragrunt resource files for local AWS services, with pinned versions.
6. Progressively add Argo CD, Istio, and failure/rollback exercises, updating this same file after each meaningful executed step.

### UIER closure for the current planning phase

- **Understanding:** Minikube hosts real Kubernetes workloads; LocalStack emulates selected AWS APIs; Terraform/Terragrunt creates AWS-style local resources; Argo CD deploys desired state; Istio controls application traffic.
- **Implementation:** Start with a small Minikube cluster and LocalStack in Docker, then install LocalStack via Helm and build reusable Terragrunt/Terraform modules.
- **Execution:** Only document creation and research have been performed in this session; deployment commands are available but are **not yet run**.
- **Results:** A complete learning sequence and reproducible verification targets are documented; runtime success, failure and edge cases remain to be measured on the actual laptop.

### 11 October 2026 follow-up: source review, learning plan, and traceability

The preceding entries remain historical evidence of the earlier planning session. In the current Windows workspace, the user asked to review the sources and ZIP, then explicitly directed us to make the learning plan before implementation.

- **Observed:** Read-only checks found a stopped `minikube` profile with Docker driver/containerd runtime, configured with 3 CPUs and 3072 MiB. Docker is running Linux containers. These checks do not establish workload readiness; no cluster start or deployment was performed.
- **Documented:** [LEARNING_PLAN.md](<../../../../../../Goal/LEARNING_PLAN.md>) records the current proposed sequence: local foundation, Terraform namespace, Terragrunt, Docker/Kubernetes, Kustomize, Helm, Argo CD, Istio, then identity/persistence and TLS/operations. LocalStack is optional later work. This replaces the earlier immediate LocalStack sequence for the current learning scope.
- **Traceability:** [TASK-001 - Source review and Minikube learning plan](<../../../../../../tracebility-doc/TASK-001-SOURCE-REVIEW-AND-MINIKUBE-LEARNING-PLAN.md>) contains the UIER record, evidence, limitations, and actionable handover requested through the `task-tracebility-doc` skill.
- **Proposed next scope:** Inspect the existing cluster and complete a dedicated Terraform namespace lifecycle exercise when the user directs implementation. No numbered successor has been assigned, and this entry does not authorize executing it.
