# order-processing-lab: Build Your Own DevOps Platform (Local)

**Purpose:** Learn Terraform, Terragrunt, Kubernetes, Kustomize, Argo CD and Istio on Windows + WSL2 + Docker Desktop. This starter is generic and uses no employer code or secrets.

## Stage 0: Prerequisites

- Windows with WSL2 Ubuntu; Docker Desktop using Linux containers and WSL integration.
- Recommended: 16 GiB system RAM, with ~8 GiB available to Docker/WSL for the full lab. Smaller machines may need to install components separately.
- Inside WSL Ubuntu: `docker`, `terraform`, `terragrunt`, `kubectl`, `kind`, `git`, `curl`; later `istioctl`.
- Install tools from official pages: [Kind](https://kind.sigs.k8s.io/), [Terraform](https://developer.hashicorp.com/terraform/install), [Terragrunt](https://docs.terragrunt.com/getting-started/install/), [kubectl](https://kubernetes.io/docs/tasks/tools/), [Istio](https://istio.io/latest/docs/setup/getting-started/).

```bash
bash scripts/preflight.sh
```

Example output:

```text
OK: docker
OK: terraform
OK: terragrunt
OK: kind
OK: kubectl
OK: git
OK: curl
OK: Docker daemon reachable
```

## Stage 1: Provision a cluster with Terragrunt

```bash
cd iac/live/local/kind
terragrunt run init
terragrunt run plan
terragrunt run apply
kubectl config use-context kind-order-processing-lab-dev
kubectl get nodes -o wide
cd ../../../..
```

Example *expected*, not executed here:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
kind-order-processing-lab-dev switched.
order-processing-lab-dev-control-plane   Ready   control-plane
order-processing-lab-dev-worker          Ready   <none>
```

HCL flow: `context.hcl`, `env.hcl`, `project.hcl` -> `common.hcl` -> child `terragrunt.hcl`. `root.hcl` provides shared Terraform arguments; the child `terragrunt.hcl` generates a local-state backend in its own folder, NOT inside the disposable Terragrunt cache. The Terraform module uses the `tehcyx/kind` provider to build one control plane and one worker.

**Note:** Kind clusters cannot be modified in-place by this provider. This lab demonstrates create/destroy, not in-place node-pool scaling.

## Stage 2: Build container images and deploy Kubernetes objects manually

```bash
bash scripts/build-and-load.sh
kubectl apply -k gitops/overlays/dev
kubectl rollout status deployment/frontend -n order-processing-lab
kubectl rollout status deployment/backend -n order-processing-lab
kubectl get deploy,svc,pods,configmaps,serviceaccounts -n order-processing-lab
```

Example *expected*:

```text
deployment.apps/frontend successfully rolled out
deployment.apps/backend successfully rolled out
frontend   1/1
backend    1/1
```

Test backend alone:

```bash
kubectl port-forward -n order-processing-lab svc/backend 8082:80
# In another terminal:
curl http://localhost:8082/hello
```

Example:

```json
{"message":"Hello from order-processing-lab backend","version":"v1","pod":"backend-..."}
```

The web page will load if you port-forward frontend, but its `/api/hello` button needs the Istio ingress stage below.

## Stage 3: Install Istio and expose a shared ingress

Install `istioctl` from its official release instructions first. Then:

```bash
bash scripts/install-istio.sh
kubectl get pods -n order-processing-lab
kubectl apply -k gitops/overlays/mesh
kubectl get gateway,virtualservice -n order-processing-lab
kubectl get svc -n istio-system
kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80
```

If the last service name is not present, inspect the `istio-system` services and the demo-profile installation logs before proceeding. In a **second terminal**:

```bash
curl http://localhost:8080/api/hello
```

Example: a JSON object with `"version":"v1"`. Open `http://localhost:8080` to see the frontend and call the backend via the same host.

The `demo` profile is for learning, not production. Both app Deployments are restarted after labeling the namespace for sidecar injection; existing Pods don't gain sidecars until recreated.

## Stage 4: Adopt the manifests into Argo CD GitOps

```bash
bash scripts/install-argocd.sh
kubectl -n argocd get pods
kubectl -n argocd port-forward svc/argocd-server 8081:443
```

Visit `https://localhost:8081` and accept the **local self-signed certificate warning only for this lab**. Find the initial admin password via:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

**Required before the next command:** create your own GitHub repo, commit and push the extracted files to the `main` branch, edit `gitops/argocd/order-processing-lab-application.yaml` to use its real GitHub URL, and commit/push the fix. Argo CD running in Kind cannot read unpushed files from your laptop. A public lab-only repository is easiest; a private repo requires credentials.

The starter Application begins at `gitops/overlays/dev`; apply it:

```bash
kubectl apply -f gitops/argocd/order-processing-lab-application.yaml
kubectl -n argocd get applications
```

A successful sync makes `order-processing-lab` **Synced / Healthy** once all desired resources are ready. To switch to mesh management, change its `spec.source.path` to `gitops/overlays/mesh` in the Application file and re-apply that file. Push changes when you edit other files within the selected overlay.

**Ownership rule:** Once Argo CD owns an object, stop using direct `kubectl apply -k` for routine changes. Change Git instead.

## Stage 5: Try a 90/10 Istio canary

Switch the Application path to `gitops/overlays/canary` and re-apply the Application. The canary adds a `backend-v2` deployment and a DestinationRule. It deliberately reuses the same learning image with `APP_VERSION=v2` so you can observe traffic rather than test different code.

While the ingress port-forward remains running:

```bash
bash scripts/sample-traffic.sh
```

Example results, probabilistic:

```text
{"version":"v1", ...}
{"version":"v1", ...}
{"version":"v2", ...}
{"version":"v1", ...}
```

The virtual service assigns 90% of requests to v1 and 10% to v2. With 30 requests you might see 0, 2, 3 or more v2 responses; a larger sample approaches the configured split.

## Clean up

Stop all port-forwards. Then:

```bash
cd iac/live/local/kind
terragrunt run destroy
```

Expected result: Kind cluster removed (and all workloads, including Argo CD and Istio, removed with it). Check `kind get clusters` afterward.

## Verify and learn

- `docs/ARCHITECTURE.md`: infrastructure, GitOps and traffic as independent paths.
- `docs/EXPERIMENTS.md`: Git drift, canary, rollback, and a future mTLS exercise.
- `docs/TROUBLESHOOTING.md`: common failure cases and checks.

## Security / limitations

- No Azure deployment, credentials, ACR, Key Vault, TLS automation or company-specific settings.
- Terraform state and kubeconfig are sensitive; the `.gitignore` excludes local Terraform state.
- Local Docker tags are fine for Kind but not portable to a remote Argo CD-managed cluster; a remote cluster needs a pullable image registry.
- The `stable` Argo CD installer and `stable-alpine` nginx base are moving tags. Pin versions/digests for reproducible or production builds.
- The lab only runs in a real Docker/WSL installation. Static checks are not equivalent to actual installation tests.

## Reference naming adaptation

Updated on 2026-10-11 at the user's request.
Project identifiers in these notes and the starter archive use generic learning names.
Example application hostnames use orders.example.test and are illustrative.
These copies are adapted references, not exact originals or proof of a deployed environment.
The starter archive still demonstrates Kind. The active course uses the existing Minikube profile.
