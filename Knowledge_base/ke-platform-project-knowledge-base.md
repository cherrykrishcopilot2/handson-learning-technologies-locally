# KE Project: Consolidated Platform Knowledge Base and Learning Lab

> **Snapshot date:** 2026-10-10 (Asia/Kolkata)  
> **Scope:** KE project discussions, accessible uploaded project text sources, relevant prior conversation context, and the separate local DevOps learning-lab plan.  
> **Status:** Living reference. This is an evidence-informed synthesis, **not** a live audit of Azure, GitHub, Kubernetes, or the user's laptop.  
> **Owner/use:** Private engineering study and working notes. Do not publish the company-specific portions in a public GitHub repository.

## 0. How to use this document

This document collects what is currently known about the **order-portal / PSS CF Azure platform** and closely related workstreams (GitOps, Argo CD, Terraform/Terragrunt, GitHub Actions, ARC runners, identity, certificates, security, and future platform automation). A distinct section records the **local learning lab** for Terragrunt, Kubernetes, Argo CD, Istio, and potentially LocalStack, with Codex assisting implementation.

### Evidence/status legend

| Marker | Meaning |
|---|---|
| **DOCUMENTED** | Explicitly stated in uploaded KT/README/repository screenshot summaries. This means the source *says* it, not that current live state was independently queried. |
| **CONVERSATION** | Stated by the user or described in relevant project chats, without a separate live validation in this document. |
| **INFERRED** | Reasonable architectural interpretation, **not** confirmed by the available implementation. |
| **OPEN** | Missing, ambiguous, conflicting, or awaiting verification. |
| **PLANNED** | Discussed next step, not performed. |
| **EXECUTED** | An actual action with observable output in the accessible record. |
| **EXAMPLE** | Illustrative command/output, not an executed result. |

**Important provenance limitation:** The available `.txt` files frequently contain *earlier assistant reconstructions of user-shared screenshots and KT transcripts*. The original live repositories, full screenshots/video frames, portal state, and secrets are not all inspectable in this export. Treat a filename/path/value quoted from such material as **documented in the provided notes**, and validate it against source control before changing production. Not every historical KE chat can be guaranteed to be visible. Material recovered from prior conversations is explicitly flagged when applicable.

**Security boundary:** Intentionally omit passwords, PATs, admin bootstrap secrets, actual access tokens, credential values, private-key material, confidential screenshots, and subscription/tenant GUIDs. Project resource names, paths, and high-level design are retained for private use.

## 1. Executive project summary

### 1.1 What is being built?

**order-portal** (also referred to as order-portal Portal; name was under discussion in KT) is an enterprise application platform. Its visible application pattern is **four React micro-frontends (MFEs) and four Python API backends**, with shell/dashboard/admin/agent experiences and a centralized authentication/authorization service, **Keycloak**. Infrastructure and deployments are managed by a DevOps/platform team rather than manually installed by each application developer. **[DOCUMENTED: S1, S2]**

The broad architecture is:

```text
                    DEVELOPERS AND SOURCE REPOS
               React MFEs + Python API repositories
                               |
                      GitHub Actions CI
                               |
                          Docker images
                               |
                    Azure Container Registry
                    acrplatformnonprodwestus002
                               |
                        image:short-SHA
                               |
                deployment / platform GitOps repos
                               |
                   validation / review / approval
                               |
                 GitHub CD orchestration + Argo CD
                               |
                        Kubernetes API
                               |
                   AKS: nonprod westus -002
                               |
      +------------------------+--------------------------+
      |                        |                          |
  Application Pods         Keycloak                  Shared Istio
  React / Python           StatefulSet              ingress gateway
      |                        |                          |
      +---------------+--------+                          |
                      |                                   |
               PostgreSQL and KV                    HTTPS / paths
                      |                                   |
                Internal Azure network and private services
```

This diagram is a **simplified functional map**: Argo CD manages Kubernetes desired state; ACR is the image source; the user's HTTPS traffic arrives through Istio, which routes to Services/Pods. Argo CD does **not** carry end-user application traffic.

### 1.2 Organizational/project delivery context

- The project was described in induction/KT as an enterprise-customer delivery, with work allocated across teams identified in discussion as **SW1/SW2**. The exact contractual division of responsibilities and formal SOW need checking. **[CONVERSATION]**
- The platform team builds/maintains Azure and GitOps plumbing; application teams own React/Python source. **[DOCUMENTED]**
- The platform/nonprod AKS is in **West US**; the main currently studied cluster is `aks-platform-nonprod-westus-002`. **[DOCUMENTED]**
- Nonprod deployment discussions identify **Bumsy** as an approver/platform owner. Approval assignments can change; current CODEOWNERS/GitHub Environment configuration should prevail. **[CONVERSATION]**
- Platform responsibilities include AKS, ACR, Key Vault, managed identities, PostgreSQL, networking, certificates, Argo CD, Kustomize manifests, GitHub workflows, runner architecture, and platform automation. **[DOCUMENTED + CONVERSATION]**

### 1.3 The memorable separation of responsibilities

| System | Main responsibility | Must not be confused with |
|---|---|---|
| **Terragrunt** | Configure/orchestrate reusable Terraform infrastructure modules and environments | A cloud provider or Kubernetes controller |
| **Terraform** | Calculate/manage infrastructure desired state; write Terraform state | Argo CD application reconciliation |
| **AKS/Kubernetes** | Run containerized workloads on nodes and reconcile Kubernetes resources | Terraform state management |
| **GitHub Actions CI** | Build/test/scan images and update deployment references | Deploying apps directly by default |
| **GitOps repositories/Kustomize** | Declare application manifests and overlays | The cluster's runtime state |
| **Argo CD** | Compare Git desired state to target cluster state; sync and assess health | Building Docker images or routing HTTP |
| **Istio Gateway/VirtualService** | Accept and route application traffic | Creating AKS node pools |
| **Keycloak** | Authenticate users; provide role/identity integration | Azure managed identity for workloads |
| **Azure Key Vault** | Store secrets/certificates/keys | Automatically creating every corresponding Kubernetes Secret without a controller/workflow |
| **ARC** | Dynamically create GitHub Actions runner Pods in Kubernetes | Generic Kubernetes autoscaling alone |

## 2. Source and conversation coverage

### 2.1 Directly accessible uploaded text (10 files)

| Source ID | Accessible filename | Primary subject |
|---|---|---|
| S1 | `1ST-KT.txt` | First KT transcript: enterprise portal, React/Python services, CI/CD handoff and deployment process. |
| S2 | `KT Chat conversation.txt` | Expanded KT Q&A, service manifests, Keycloak, secrets, GitOps, certificate exploration. |
| S3 | `KT CHAT whole.txt` | Longer combined KT and IaC discussion, including evolution from AKS to AKS-002, Databricks, networking and Azure infrastructure. |
| S4 | `2nd KT video+ portal images.txt` | Reconstructed second KT, actual portal-derived AKS overview, four node pools and resource settings. |
| S5 | `Terraform setup Terragrunt file.txt` | Terragrunt/Terraform layouts, AKS-002, ACR pair, Storage, root/context/env/common/project HCL. |
| S6 | `Argocdsetup.txt` | Argo CD install/bootstrap repo, hub/spoke cluster inventory, ApplicationSets, projects and workflows. |
| S7 | `Githubworkflow setup in modgitops.txt` | PR validation, Argo CD promotion, DAST orchestration, reusable workflows and security tests. |
| S8 | `Cluster aks-platform-nonprod-westus.txt` | Istio shared Gateway, VirtualService, application routes and certificate reference. |
| S9 | `Readme.txt` | GitOps README summary: internal ingress, DNS, Key Vault-to-Kubernetes TLS certificate sync. |
| S10 | `Current system knowledge graph(16-9-26).txt` | Condensed system map: AKS, secrets, ingress, Keycloak, Shell API, certs. |

### 2.2 Project discussion themes also incorporated

Accessible KE project history includes discussions about: order-portal KT; a first-90-days system map; Terragrunt; SSL/DNS/hostnames; Azure Key Vault and certificate rotation; Kubernetes headless Services, Keycloak, objects, probes and ingress; GitHub Action workflows; Argo CD; Black Duck; company induction; Azure Durable Functions/self-service portal; ARC runner identity and namespace/team architecture; golden runner-image factory/security hardening; and the **local Codex-based learning lab**.

For live runner designs and later changes (roughly Sep 18–Oct 7), some facts were recovered from prior-conversation context rather than an uploaded ARC repository. See section 15 and mark these **CONVERSATION** rather than directly repo-verified.

### 2.3 Coverage boundaries

- This synthesis is **not** a full exported transcript of every chat, a clone of private GitHub repositories, or a guarantee that all screenshots are reproduced.
- Earlier summaries contain occasional changes in assumed repo name, sync mode, and version. These disagreements are **preserved in section 20** rather than silently resolved.
- Current production posture, live Azure resources, approvals, resource counts, roles and deployment health are **not rechecked**.
- The local order-processing-lab artifact from earlier in this conversation is separately inspected here; it is **a drafted starter**, not proof a lab is deployed.

## 3. Repository architecture and ownership

### 3.1 Repository catalog

| Repository / directory | Reported purpose | Typical artifacts |
|---|---|---|
| `pss_devops_modernization_iac` | Environment/live infrastructure configuration | `AKS`, `AKS-002`, `ACR`, `ACR-002`, `KeyVault`, `Managed-Identity`, `Storageaccount`, `Databases-002/PostgresSQL`, `Databricks`, shared HCL files |
| `pss_fabric_azure_modules_iac` | Reusable Terraform modules used by Terragrunt | `Containers/AKS`, `Containers/ACR`, `Security/Keyvault`, `Identity/Managed_identity`, `Storage/Storage_account`, PostgreSQL Flexible Server, Databricks |
| `pss_cf_mod_argocd` | Argo CD platform control plane | Argo CD install overlays, bootstrap, projects, ApplicationSets, hub/spoke inventory and workflows |
| `pss_cf_platform_mod_gitops` | Platform Kubernetes/GitOps configuration | Keycloak, namespaces, platform ingress, cluster-specific manifests, workflows/policies in available notes |
| `pss_cf_git_ops_deployment` | Application deployment desired state in Argo documentation | App Kustomize bases/overlays, application resource manifests |
| `pss_cf_mod_gitops` | Broader GitOps repo discussed in ARC chats | ARC controller/scale-set Helm values, runner tiers, runner-network policy and environment overlays |
| `pss_cf_mod_reusable_templates` | Reusable CI/CD validation/CD workflows | OPA, Kustomize build, Kubernetes dry-run, Argo CD validate/deploy/postdeploy/rollback/test workflows |
| `pss_cf_shared_workflows` | Shared operational workflows | `Sync Key Vault Secrets To Kubernetes` workflow, specifically the ingress certificate path |
| Eight application source repos | React and Python application code | Dockerfiles, workflow builds, source changes, image creation |

**OPEN:** The notes use `pss_cf_platform_mod_gitops`, `pss_cf_mod_gitops`, and `pss_cf_git_ops_deployment` in overlapping contexts. Do not assume they are the same repository. Confirm actual Git URLs, owners and Application `spec.source.repoURL/path` before operational use. **[S1–S3, S6–S7, conversation ARC notes]**

### 3.2 Why multiple repositories?

```text
LIVE INFRASTRUCTURE CONFIG              REUSABLE MODULES
pss_devops_modernization_iac ---------> pss_fabric_azure_modules_iac
              |                                     |
          Terragrunt                             Terraform
              +-------------------+-----------------+
                                  |
                              Azure resources
                                  |
                +-----------------+------------------+
                |                                    |
     ARGO CONTROL PLANE REPO                 APPLICATION GITOPS REPO(S)
       pss_cf_mod_argocd                    pss_cf_platform_mod_gitops
                |                            pss_cf_git_ops_deployment
          Install/bootstrap                         Kustomize
         Projects/AppSets                               |
                +--------------- Argo CD ---------------+
                                      |
                               Kubernetes API
                                      |
                              Workloads and routing
```

The distinct repository roles make **platform provisioning**, **Argo control-plane lifecycle**, **application desired state**, and **build/scan automation** independently manageable. This separation is especially helpful during incidents: identify *which layer owns the broken resource* before editing a file.

## 4. Application services and interfaces

### 4.1 Application catalog

The KT describes **4 React frontends + 4 Python backends**, broadly:

| Functional module | UI workload (MFE/frontend) | API workload | Notes |
|---|---|---|---|
| Shell | `order-portal-shell` | `order-portal-shell-api` | Shell/home experience and related API |
| Admin | `order-portal-admin-mfe` | `order-portal-admin-api` | Admin experience and API |
| Agent | `order-portal-agent-mfe` | `order-portal-agent-api` | Agent experience and API |
| Dashboard | `order-portal-dashboard-mfe` | `order-portal-dashboard-api` | Dashboard experience and API |

**DOCUMENTED:** Routing destinations above appear in S8. **OPEN:** Exact repository slug per app, container-port definitions, environment variables, endpoint implementation, and live replica count for all eight need direct repository inspection. Don't infer that every `*-api` has the same probes, replicas or namespace simply because the Shell API does.

### 4.2 Distinguishing frontends and backends

- Frontend development framework: **React**, including micro-frontend modules. Frontend variables were described as `.env`/build-time environment inputs in app/source CI context. **[S1, S2]**
- Backend development framework: **Python** APIs. Nonsecret settings described via `appsettings.json`, with secret material sourced externally from Azure Key Vault. **[S1, S2]**
- Name heuristics used in KT: `MFE` for micro-frontend, `API` for backend; the shell frontend may not use `MFE` in its visible service name. **[S1]**
- Keycloak integrates login/role management; modules available depend on authorization. **[S1, S2]**

### 4.3 Real deployment example

An Agent API developer merges new Python code into the source branch. CI builds a Docker image, pushes an immutable-ish SHA-tagged image to ACR, and the deployment repo changes `newTag`. A PR receives validation and required approval, the promotion/deployment workflow invokes Argo CD, and Kubernetes rolls the application to the new image. If the API remains unhealthy, the CD workflow's postdeploy/rollback rules become important. **[S1, S7]**

## 5. Azure inventory and two infrastructure generations

### 5.1 Current nonprod platform (primary study target)

| Setting | Value from uploaded material | Status |
|---|---|---|
| AKS name | `aks-platform-nonprod-westus-002` | DOCUMENTED |
| Resource group | `rg-ips-platform-nonprod-westus-001` | DOCUMENTED |
| Location | `westus` / West US | DOCUMENTED |
| Node pools | `system`, `argocd`, `keycloak`, `order-portal` | DOCUMENTED |
| Container registry | `acrplatformnonprodwestus002` | DOCUMENTED |
| Network plugin/policy | Azure CNI node subnet / Azure network policy | DOCUMENTED from portal/IaC notes |
| API model | Private AKS (`private_cluster_enabled=true`) | DOCUMENTED in IaC |
| SKU/tier | Base / Free | DOCUMENTED from portal summary |
| Portal Kubernetes version | `1.35.6` in source snapshot | DOCUMENTED snapshot; may differ from IaC |
| IaC Kubernetes version | `1.34.4` in Terragrunt screenshot | DOCUMENTED snapshot; needs comparison |
| AKS identity | User-assigned managed identity; `pss-cf-platform-nonprod-westus-002` named in IaC discussion | DOCUMENTED as configuration; role assignments unverified |
| Istio service mesh | `mode="Istio"`, managed revision `asm-1-29` in IaC snapshot | DOCUMENTED as configuration |

Source: **S4, S5**, supplemented by S3.

### 5.2 Node-pool map

| Pool | Intended workload | Reported configuration | Scheduling notes |
|---|---|---|---|
| `system` | Kubernetes/system services | 1 node; `Standard_D4s_v3`; autoscaling disabled | Default system pool; Azure controls other system internals |
| `argocd` | Argo CD | 1 configured node; autoscale min 1/max 2; `Standard_D4s_v3`; max Pods 30 | Taint `dedicated=argocd:NoSchedule`; Argo install tolerations/selection needed |
| `keycloak` | Keycloak identity service | 1 node; autoscale off; `Standard_D4s_v3`; max Pods 20 | Taint `dedicated=keycloak:NoSchedule`; Keycloak uses `nodeSelector: agentpool=keycloak` and toleration |
| `order-portal` | order-portal apps | IaC: node_count 1, autoscale min 1/max 3; `Standard_D4s_v3`; max Pods 15 | Apps use `nodeSelector: agentpool=order-portal`; portal later showed target 2 nodes |

**Reconciliation warning:** Node count differs between desired IaC screenshot (`node_count=1`) and portal target count (`2`) for `order-portal`. An autoscaled pool can legitimately differ from an initial count; check live `az aks nodepool show` and history before claiming drift. **[S4, S5]**

**Capacity example (theoretical, not allocatable):** Three `Standard_D4s_v3` `order-portal` nodes would provide 12 vCPU / 48 GiB raw VM memory in aggregate, before system reservation and kube overhead. **[S4]**

### 5.3 Older/parallel `AKS/` configuration

**Do not conflate with `AKS-002/`**. S3 describes `AKS/` as an older/first cluster configuration using the `reactpool` workload pool rather than `order-portal`. Its VNet/subnets were described as more hard-coded, including `VNET-SHARED-QA-WESTUS-002`. Both branches use system/Argo/Keycloak pools but differ in resource/network/identity choices. The corresponding `ACR/` is `acrplatformnonprodwestus001`, whereas `ACR-002/` is `acrplatformnonprodwestus002`. **[S3, S5]**

### 5.4 Networking summary

The `AKS-002` IaC notes include:

```hcl
network_profile = {
  network_plugin    = "azure"
  service_cidr      = "10.0.0.0/16"
  dns_service_ip    = "10.0.0.10"
  load_balancer_sku = "standard"
  outbound_type     = "userDefinedRouting"
  network_policy    = "azure"
}
```

- Private AKS API access implies the runner/Argo execution environment needs routing, DNS, authentication and authorization to the private endpoint. **[S5, S6]**
- Azure VNet discussed: `VNET-PLATFORM-SHARED-WESTUS`; infrastructure subnet `argocd-nodepool`; private endpoint subnet `private-endpoints`. **[S3, S5]**
- **`userDefinedRouting`** means planned outbound routing depends on surrounding networking and route tables; the exact firewall appliance/NAT hops are not demonstrated by these sources. **OPEN**.
- **Private AKS API** and **private/internal application ingress** are separate boundaries. Do not assume either automatically configures the other.
- Workload scheduling uses `nodeSelector`, labels, taints and tolerations; Kubernetes node pools in AKS map onto actual Azure worker VMs.

### 5.5 ACR images and access

| Registry | SKU | Public network access | Admin enabled | Notes |
|---|---|---|---|---|
| `acrplatformnonprodwestus001` | Premium | Disabled | True | Associated by naming/network with older `AKS/` configuration; branch resource tag noted |
| `acrplatformnonprodwestus002` | Premium | Disabled | True | Associated with `AKS-002` in portal/project notes; network inherited via common HCL |

**Security interpretation:** `admin_enabled=true` is visible in IaC, but there is **no proof** that AKS/runtime pipelines use ACR admin credentials. Verify `AcrPull` roles, Kubelet/managed identity permissions, private endpoint/DNS configuration and actual build/pull auth. Enabling the admin account is a posture worth reviewing rather than automatically copying into new environments. **[S5]**

### 5.6 Key Vault

- `KeyVault/terragrunt.hcl` calls reusable `Security/Keyvault` module. **[S3]**
- Vault naming input `kv-ips`, private networking, public network disabled, subnet `private-endpoints`, Azure RBAC authorization (`enable_rbac_authorization=true`). **[S3]**
- Certificate source vault name reported as `kv-ips-dev-westus-001`. **[S9]**
- `key_names = {}` in an active configuration excerpt, so the shown unit does not explicitly declare keys there. **[S3]**
- Older `key_permissions`/`secret_permissions` lists are not the primary authorization mechanism when RBAC authorization is enabled; inspect Azure RBAC role assignment scope. **[S3]**
- **OPEN:** Exact identity-to-vault role assignments, network private DNS resolution, actual secret/certificate inventory, certificate owner and rotation automation policy.

### 5.7 User-assigned managed identity

`Managed-Identity/terragrunt.hcl` calls an identity module, with naming around `pss-cf-platform`, `nonprod`, `002`, and the same platform resource-group family. Azure services can authenticate via managed identity rather than stored passwords; the notes **do not prove all consumers' precise role assignments**. **[S3, S5]**

### 5.8 PostgreSQL Flexible Server

| Attribute | Reported source configuration |
|---|---|
| IaC module | `Databases/PostgreSQL-Flexible-Server` |
| Prefix/environment/instance | `psql-platform` / `nonprod` / `002` |
| Engine version | PostgreSQL 16 |
| SKU | `GP_Standard_D2s_v3` |
| Storage | 32,768 MB |
| Backup retention | 14 days |
| Geo-redundant backup | False |
| Storage auto-grow | True |
| Public network | Disabled |
| Delegated subnet | `postgres-db` |
| Private DNS zone | `privatelink.postgres.database.azure.com` |
| Database | `keycloak`, UTF8, collation `en_US.utf8` |

The Keycloak StatefulSet connects to the PostgreSQL `keycloak` database; identity data must persist independently of its Pods. **[S2, S3]**

**OPEN:** An East US-named private DNS zone *resource group* appears in PostgreSQL Terraform notes while the workload is West US. It may be shared DNS or stale configuration. Validate rather than changing automatically. **[S3]**

### 5.9 Storage / ADLS Gen2-style account

The `Storageaccount` live config uses module `Storage/Storage_account`. The described account `dbxplatformdevwestus001` is `StorageV2`, Standard, LRS, Cool tier, minimum TLS 1.2, hierarchical namespace enabled, public network disabled. **[S5]**

- **HNS** makes it suitable for ADLS Gen2-style filesystem semantics.
- The active unit appeared to contain **no child containers, file shares, queues or tables declared**.
- Private endpoint entries were shown empty (`private_endpoints={}`) despite public access being disabled. **OPEN:** Which other resource creates connectivity, or is the configuration incomplete? **[S5, S3]**
- Shared Key access was enabled in this storage configuration snapshot; actual workload auth requires checking separately. **[S5]**
- The name begins with `dbx`, suggesting a Databricks association, but **no explicit Databricks consumption of this account was proven**. **[S3]**

### 5.10 Databricks/data platform

The `Databricks/terragrunt.hcl` configuration was described as using `Databricks/Azure-Databricks` reusable module, `Premium` SKU, and a VNet-injected workspace with `DBX-PLATFORM-SHARED-WESTUS` network, public/private delegated subnets and a private endpoint subnet. The summary mentions `databricks_public_access_enabled=false` and `no_public_ip=true`. **[S3]**

**OPEN:** Whether it is actively processing order-portal data, how it authenticates to storage, workspace identity, subnet NSGs, and precise storage mount/Unity Catalog integrations. Naming is not proof of application dependency.

## 6. Terragrunt and Terraform: detailed architecture

### 6.1 Why this is a Terragrunt repository, not just raw Terraform

The infrastructure repository holds **resource/environment-specific inputs**, while shared Azure resource implementations live in reusable Terraform modules. Terragrunt resolves configuration inheritance and fetches the module; Terraform creates/plans/destroys resources and manages resource state. **[S5]**

```text
pss_devops_modernization_iac/
|
+-- context.hcl       Which branch/environment?
+-- env.hcl           Subscription/RG/region/VNet/subnets by env
+-- project.hcl       Project, owner, module repo and version
+-- common.hcl        Normalizes shared data for resource folders
+-- root.hcl          Remote state and generated provider config
|
+-- AKS-002/terragrunt.hcl
+-- ACR-002/terragrunt.hcl
+-- KeyVault/terragrunt.hcl
+-- Managed-Identity/terragrunt.hcl
+-- Databases-002/PostgresSQL/terragrunt.hcl
+-- Storageaccount/terragrunt.hcl
+-- Databricks/terragrunt.hcl
+-- AKS/terragrunt.hcl       Earlier/parallel platform settings
+-- ACR/terragrunt.hcl       Earlier/parallel registry
```

The discussed child-file pattern:

```hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "common" {
  path   = find_in_parent_folders("common.hcl")
  expose = true
}

terraform {
  source = "${include.common.locals.iac_modules_repo}//Containers/AKS?ref=${include.common.locals.module_ref}"
}
```

**Interpretation:** The child loads global behavior and shared locals, then points to a versioned source module. `expose=true` permits referencing shared `locals` through the `include` object. **[S5]**

### 6.2 HCL file-by-file map

| File | Source-described role | Important details |
|---|---|---|
| `context.hcl` | Derive active environment | `BRANCH_NAME` fallback `GITHUB_REF_NAME`; branch alias mapping; repository name used in state path |
| `env.hcl` | Select Azure environment values | `dev` populated with West US RG/VNet/subnets; staging/prod screenshot contained placeholders; QA/stage alias coverage uncertain |
| `project.hcl` | Standardize project/module metadata | `project_name="Platform"`, owner from `GITHUB_ACTOR`/username, default instance `001`, module repo/version |
| `common.hcl` | Normalize shared settings | Reads context, environment and project settings, exposes subscription/RG/location/subnets/module refs |
| `root.hcl` | Control Terraform machinery | `azurerm` backend, generated backend/provider files, provider version, state key structure |
| Resource `terragrunt.hcl` | Configure one infrastructure unit | Passes resource-specific inputs such as node pools, networking, identity, image registry, server options |

**Source-shown branch alias pattern** (snippet from conversation summary; inspect real repo before editing):

```hcl
branch_name = lower(get_env("BRANCH_NAME", get_env("GITHUB_REF_NAME", "")))

env_aliases = {
  dev     = "dev"
  qa      = "qa"
  stage   = "stage"
  staging = "staging"
  prod    = "prod"
}
```

**OPEN:** A feature branch name not mapped in `env_aliases` may fail direct lookup unless CI explicitly injects a supported `BRANCH_NAME`. `env.hcl` shown in a snapshot does not visibly define every alias's environment values. Test the actual parsing strategy in a nonproduction workflow. **[S5]**

### 6.3 Shared module repository and ref

`project.hcl` was documented using:

```hcl
module_defaults = {
  module_repo = "git::https://github.com/HON-IA/pss_fabric_azure_modules_iac.git"
  module_ref  = "v1.0.3"
}
```

The live config references module subfolders such as `Containers/AKS`, `Containers/ACR`, `Security/Keyvault`, `Identity/Managed_identity`, `Databases/PostgreSQL-Flexible-Server`, `Storage/Storage_account`, and `Databricks/Azure-Databricks`. **[S3, S5]**

**Why `//` matters:** In Terraform Git module sources, the double slash selects a subdirectory within the downloaded repository; the `?ref=` suffix selects the Git ref. The **repository and ref are snapshot facts**, not confirmation that the current live release still uses `v1.0.3`.

### 6.4 Remote state and generated files

`root.hcl` was described as configuring `remote_state { backend = "azurerm" ... }`, with a dedicated Azure Blob state container `project-statefiles`. The state key is built roughly from:

```text
<repository>/<path-relative-to-root>/<environment>/terraform.tfstate
```

**Illustrative example:**

```text
pss_devops_modernization_iac/AKS-002/dev/terraform.tfstate
pss_devops_modernization_iac/Databases-002/PostgresSQL/dev/terraform.tfstate
```

The root also generates `backend.tf` and `provider.tf` for child modules and pins `hashicorp/azurerm` approximately `~> 4.80.0` in the source snapshot. **[S5]**

Why distinct state keys? A planned AKS change should not share an accidental state namespace with an unrelated Key Vault/DB resource. Remote state storage is itself important infrastructure, with access, retention and locking considerations. **OPEN:** Actual state storage account name, RBAC, lifecycle/protection and drift policies are not in the accessible summary.

### 6.5 Execution model and safe commands

This is the **conceptual** resource-folder execution sequence:

```text
CI/engineer selects branch or environment
             |
         context.hcl
             |
        env/project.hcl
             |
          common.hcl
             |
  child resource terragrunt.hcl
             |
    include root.hcl settings
             |
     generate provider/backend
             |
        download module
             |
     terraform init / plan / apply
             |
         Azure provider API
             |
        remote state update
```

**EXAMPLE commands only, not executed:**

```bash
cd AKS-002
terragrunt run init
terragrunt run plan
# Do NOT execute apply against company Azure without formal approval.
```

**Illustrative plan summaries:**

```text
No changes. Your infrastructure matches the configuration.
```

or

```text
Plan: 1 to add, 1 to change, 0 to destroy.
```

The actual provider version, CLI subcommand syntax, module compatibility, backend auth and company workflow controls must be checked at execution time. **Do not copy this example as authorization to run production commands.**

### 6.6 Terraform vs Argo CD ownership boundary

A practical default is: **Terraform/Terragrunt owns infrastructure/bootstrap**, Argo CD owns **application-level Kubernetes desired state**. Do not allow both Terraform and Argo CD to independently reconcile the same Kubernetes namespace/Deployment/Secret without an explicit shared-ownership design. This is an engineering recommendation grounded in the separated repository architecture, not a confirmed universal company policy.

## 7. Kubernetes workload configuration

### 7.1 Typical resource bundle

The KT identifies these Kubernetes resources around each app:

```text
Kustomize base
  Deployment / StatefulSet
  Service (usually ClusterIP)
  ServiceAccount
  PodDisruptionBudget
  NetworkPolicy
  kustomization.yaml

Environment overlay
  kustomization.yaml
  image newTag
  env-specific configuration / patches
  SecretProviderClass or secret references (as appropriate)
```

**Caution:** KT describes these as expected for company application standards; a Kubernetes Deployment technically does not require a PDB or NetworkPolicy to exist. Those are organizational constraints rather than universal Kubernetes schema requirements. **[S1, S2]**

### 7.2 Keycloak runtime

**Documented Keycloak source snapshot:**

| Area | Setting/behavior |
|---|---|
| Controller | StatefulSet |
| Snapshot replicas | 1 (`keycloak-0`); scale-up concepts discussed separately |
| Placement | `nodeSelector: agentpool=keycloak`; matching dedicated-node toleration |
| Container image | ACR-002 Keycloak image, tag shown as `26.7.0` |
| Primary Service | `keycloak` of type ClusterIP, port 80 → target 8080 |
| Discovery Service | `keycloak-discovery`, headless (`clusterIP: None`), `publishNotReadyAddresses: true` |
| Discovery purpose | Stable Pod DNS/service discovery for Keycloak clustering/JGroups |
| Health management | Management port 9000; startup, readiness and liveness routes under `/keycloak/health/...` in screenshot summary |
| Resource requests | `cpu: 500m`, `memory: 1700Mi` |
| Resource limits | `cpu: 2000m`, `memory: 2000Mi` |
| PDB | `maxUnavailable: 1` in source snapshot |
| Runtime security | Nonroot, read-only root filesystem, privilege escalation disabled, capabilities dropped |
| Config and credentials | ConfigMap/appsettings and Key Vault/Secrets Store CSI references |
| Database | Azure PostgreSQL Flexible Server `keycloak` DB |
| Proxy | External TLS at gateway; forwarded-header-related Keycloak settings |

**[S2 and S3]**

**Health probe model:**

- Startup: has initialization completed?
- Readiness: can this container accept new work?
- Liveness: is it stuck and should kubelet restart it?

**Source paths discussed:** `/keycloak/health/started`, `/keycloak/health/ready`, `/keycloak/health/live`. Verify actual deployed Keycloak configuration before using these paths as monitoring alerts; application relative-path and management-port settings affect valid URLs. **[S2]**

**Headless Service insight:** A normal `ClusterIP` gives a stable VIP/load-balanced service destination; headless `clusterIP: None` returns underlying Pod endpoints to DNS and supports peer discovery. The existence of one replica **does not imply a full HA Keycloak deployment**.

### 7.3 Shell API runtime

Source walkthrough:

- `kind: Deployment` and **2 replicas** in the manifest snapshot. **[S2, S10]**
- Scheduled to `agentpool: order-portal` nodes; separate front-end/back-end networking and container security controls. **[S2]**
- Runs nonroot (UID/GID 1000 as described), read-only root filesystem and dropped capabilities. **[S2]**
- Receives app configuration from ConfigMap/app settings and sensitive values from Kubernetes/Key Vault secret integration. **[S2]**
- Uses readiness/liveness probes, Service, ServiceAccount, PDB and NetworkPolicy. **[S2]**
- Keycloak is consumed as an authentication/authorization dependency. **[S2]**

**OPEN:** Exact CPU/memory requests for Shell API, all env vars, image digest, rollout strategy and health endpoint are not reliably reproduced in the summary index; inspect the actual Deployment.

### 7.4 Namespaces

Namespaces encountered in platform notes: `frontend`, `keycloak`, `platform-ingress`, `aks-istio-ingress`, `argocd`. **[S2, S4, S8]** The `frontend` namespace name may contain both UI and API services; namespace name alone does not prove application framework.

**Important distinction:** `platform-ingress` holds Istio *Gateway/VirtualService configuration objects*; `aks-istio-ingress` holds the managed Istio *gateway workload and TLS Secret* in the documented platform configuration. Those names describe different scopes. **[S8, S9]**

### 7.5 How Pods are placed on specialized nodes

```text
Terragrunt node pool: keycloak
  -> AKS worker node label: agentpool=keycloak
  -> Node taint: dedicated=keycloak:NoSchedule
  -> Keycloak Pod nodeSelector + toleration
  -> Scheduler can place eligible Pod on dedicated node
```

`nodeSelector` directs placement to a label-matching node; tolerations merely allow a Pod past a matching taint. A toleration by itself **does not require** placement on that node. **[S3, S5]**

## 8. GitOps manifests and Kustomize

### 8.1 Base and overlays

Source-described layout (schematic, not an exhaustive tree):

```text
GitOps repo/
+-- base/
|   +-- keycloak/
|   +-- per-service manifests: deployment, service, serviceaccount, pdb, networkpolicy
+-- environments/
|   +-- nonprod/
|       +-- kustomization.yaml
|       +-- namespace-keycloak.yaml
|       +-- namespace-platform-ingress.yaml
|       +-- keycloak/
|       +-- application-specific configuration
+-- clusters/
|   +-- aks-platform-nonprod-westus-002/
|       +-- kustomization.yaml
|       +-- nonprod-ingress/
|           +-- kustomization.yaml
|           +-- platform-ingress-gateway.yaml
|           +-- platform-ingress-vs.yaml
+-- .github/
    +-- workflows/
    +-- config/
```

The README described `clusters/aks-platform-nonprod-westus-002` as a **deploy entry point / Argo CD Application path**. **[S8, S9]**

### 8.2 Kustomize mental model

**Base:** reusable Kubernetes resource templates. **Overlay:** environment-specific patches/images/ConfigMaps. `kustomization.yaml` composes the resources and transformations.

For example, after CI publishes an image, a GitOps overlay might contain:

```yaml
images:
  - name: example-image
    newName: example-registry.example.com/agent-api
    newTag: abc1234
```

**EXAMPLE ONLY:** Host/image/tag above are generic placeholders. The KT describes **first seven SHA characters** as the commonly used image tag and a PR to `nonprod` as the promotion step. **[S1, S2]**

Argo CD can render a Kustomize directory as desired state. It is not correct to say Argo only reads the Kustomization file and never looks at referenced YAML. Kustomize recursively builds the referenced manifests; unreferenced files are not included in that build. **[S1, S2]**

### 8.3 Why resource labels, image tags, and Services matter

A seemingly simple image change crosses several layers:

1. GitOps image ref changes.
2. Kustomize renders a new Deployment Pod-template image.
3. Argo CD compares desired vs live and syncs if authorized/configured.
4. Kubernetes Deployment controller creates a new ReplicaSet/Pods for the changed template.
5. Pod kubelet pulls image from ACR using configured authorization/connectivity.
6. Readiness determines if new Pod can receive Service traffic.
7. Istio/Gateway routes ultimately select ready endpoints via Kubernetes Services.

**Failure separation:** `ImagePullBackOff` is not the same fault as `OutOfSync`, `CrashLoopBackOff`, or an Istio 503.

## 9. GitHub Actions: CI, PR validation, CD and security

### 9.1 Different workflow responsibilities

| Workflow (documented basename) | Trigger | Purpose |
|---|---|---|
| Source-repo build workflows | Developer changes/push/merge | Build/test/scan container, push to ACR, produce short SHA tag; implementation maturity varied in KT |
| `pr-deployment-validation.yml` | PR opened/edited/reopened/synchronized targeting `nonprod`/`prod`; manual capability mentioned | OPA/Conftest → Kustomize build → Kubernetes dry-run |
| `cd-argocd-promotion.yml` | Push to `dev`, `qa`, `staging`, `nonprod`, `prod` | Plan/validate → Argo sync → postdeploy health → conditional rollback → test suite |
| `dast-pipeline.yml` | `workflow_dispatch` for `qa`, `nonprod`, `prod` | Config-driven security scan sequence and reporting |

**[S1, S7]**

### 9.2 Pull request validation gates

```text
PR targeting nonprod/prod
       |
       v
OPA + Conftest policy rules       (Policy allowed?)
       |
       v
Kustomize build                  (Can desired YAML render?)
       |
       v
kubectl dry-run                  (Kubernetes schema/API acceptable?)
       |
       v
Review + required approval + merge
```

GitHub workflows call reusable implementations from `HON-IA/pss_cf_mod_reusable_templates` rather than duplicating every stage inline. **[S7]**

- PR target `github.base_ref` selects environment variables, including a prod vs nonprod environment mapping.
- `needs:` forms explicit sequential gates.
- Example policy categories discussed include labels, resource limits, registry/security/NetworkPolicy; the **actual OPA rules are not exhaustively known**.
- Kustomize render is not deployment.
- `kubectl --dry-run` behavior depends on client/server mode and API access; verify the reusable workflow before concluding it exercises the live private cluster.

### 9.3 Argo CD promotion workflow

Source-described CD sequence:

```text
Push into environment branch
           |
          plan
           |-- detect changed services: github.event.before -> github.sha
           |-- validate manifests and Argo diff
           |-- outputs: app, has_changes, changed_workloads
           |
       has_changes?
       /          \
      no          yes
      |            |
     stop        deploy
                   |-- prod approval as configured
                   |-- Argo CD application sync
                   |-- prune=true in documented call
                   v
                post_deploy
                   |-- wait Healthy
                   |-- focus on changed workloads
                   v
                 healthy?
                /       \
               yes       no
               |          |
               |       rollback (when enabled/allowed)
               |          |
               +----------+
                          |
                       test_suite
```

Reusable workflow basenames include `argocd-validate.yml`, `argocd-deploy.yml`, `argocd-postdeploy.yml`, `argocd-rollback.yml`, `argocd-test-suite.yml`. **[S7]**

- **`has_changes`** avoids needless sync for irrelevant updates.
- **`changed_workloads`** keeps health/rollback attention on the changed app rather than preexisting failures elsewhere.
- **`prune: true`** means a resource removed from desired state may be deleted on sync. Treat as high-impact when changing manifests.
- A production GitHub Environment approval gate is referenced through `PROD_APPROVAL_ENVIRONMENT` or a fallback such as `prod-approval`; exact approvers are **OPEN**.
- Rollback uses a previous/last-good commit concept (`github.event.before`, with Argo history fallback described by comments). Source snapshot suggests automatic rollback enabled in one conditional path, but exact reusable-workflow semantics and prod gates require inspection.
- GitHub Actions coordinates deployment; Argo CD performs Kubernetes reconciliation.

### 9.4 Security workflow (`dast-pipeline.yml`)

`.github/config/dast-config-file.json` stores security targets and environment-specific settings; `read-config` extracts outputs with `jq`. The observed high-level dependency graph is:

```text
                       read-config
                           |
                   +-------+-------+
                   |               |
             docker-bench       kube-bench
                   |               |
                   +-------+-------+
                           |
                       scoutsuite
                           |
                   +-------+-------+
                   |               |
                 nuclei         owasp-zap
```

| Scan name | Role in supplied notes |
|---|---|
| Docker Bench | Docker/container-focused benchmarking; image list discovered from Kustomize in workflow design |
| Kube Bench | Kubernetes CIS-style cluster checks |
| ScoutSuite | Azure/cloud security posture assessment |
| Nuclei | Template-driven dynamic checks against configured URLs |
| OWASP ZAP | DAST against HTTP application endpoints; QA `baseline` mode shown |

**[S7]**

**Security configuration snapshot:** QA is populated with targets on the shared development hostname across `/shell/`, `/agent/`, `/admin/`, `/dashboard/`; severities described as low/medium/high/critical. `nonprod` and `prod` sections contain replacement placeholders in source snapshot. This does **not** prove those environments have production-ready DAST configuration. DAST reusable workflow `uses:` refs were seen on a feature branch while PR/CD use `@main`; do not equate them to released behavior. Some scan jobs use `if: !cancelled()`, apparently to gather results despite upstream scanner failure; details are in reusable workflows. **[S7]**

### 9.5 Workflow governance and networking

- `CODEOWNERS` exists, but exact owner mappings were not in accessible notes. **[S7]**
- Configured variables include `RUNNER_LABEL`, environment-specific values and production approval environment. **[S7]**
- Reusable jobs commonly use `secrets: inherit`, meaning delegated jobs can receive secrets with applicable access rules. **[S7]**
- Runner selection appears enterprise-configured rather than guaranteed GitHub-hosted. For private AKS, confirm runner network, DNS, RBAC and authentication before deploying. **[S6, S7]**
- Separate ARC self-hosted runner workstream is in section 15; do not assume every GitOps workflow already uses those ARC runner sets.

### 9.6 Black Duck

A project learning/task conversation identified **Black Duck** as a software supply-chain/security tooling topic. It commonly relates to software composition analysis (SCA) and dependency/license/vulnerability risk, but the accessible company workflow screenshots do **not** prove the exact Black Duck job, blocking thresholds, or target repos. The general description is **background knowledge**, not documented pipeline behavior. **[CONVERSATION + OPEN]**

## 10. Argo CD platform repository and hub/spoke

### 10.1 Argo CD control plane components

The supplied Argo repo summary describes a hub AKS hosting Argo CD in namespace `argocd`, with at least: API/server, repository server, application controller and ApplicationSet controller. A dedicated `argocd` pool/taint is intended to host these workloads. **[S6]**

Argo CD's normal request path is **Argo CD application controller → Kubernetes API server**, not SSH to AKS nodes. The repo server obtains/render desired Git content; the app controller compares/syncs resources; API/UI exposes operations and status.

### 10.2 Repository structure (source summaries show variants)

The richer structure captured later in `Argocdsetup.txt` is:

```text
pss_cf_mod_argocd/
+-- .github/
|   +-- config/
|   |   +-- hub-clusters.yaml
|   |   +-- spoke-cluster.yaml
|   +-- scripts/
|   |   +-- resolve_hub.py
|   |   +-- resolve_spokes.py
|   |   +-- sync_target_options.py
|   +-- workflows/
|       +-- argocd-bootstrap.yml
|       +-- argocd-manage-clusters.yml
|       +-- sync-cluster-target-options.yml
|       +-- argocd-create-application.yml   (discussed later)
|       +-- argocd-create-namespace.yml     (discussed later)
+-- argocd/ or equivalent repository paths
|   +-- install/
|   +-- bootstrap/
|   +-- projects/
|   +-- applicationsets/
|   +-- root-app.yaml / kustomization.yaml
+-- supporting files
```

**OPEN:** Some earlier descriptions place `root-app.yaml` directly under `argocd/`; later repo walkthrough uses top-level `install/`, `bootstrap/`, `projects/`, `applicationsets/` paths and additional workflows. The **roles** are clear, but the definitive tree must come from a fresh `git ls-tree` of a named commit. **[S6]**

### 10.3 What is a hub and what is a spoke?

- **Hub:** AKS cluster where Argo CD is installed/configured.
- **Spoke:** Other cluster registered as an Argo CD deployment destination.
- **In-cluster:** Same Kubernetes cluster Argo CD is itself running on, named `in-cluster` in inventory contexts.
- **Logical ID vs physical cluster:** Inventory ID such as `pss-platform-nonprod` does not necessarily equal physical AKS name `aks-platform-nonprod-westus-002`.

**[S6]**

```text
                  Hub cluster (Argo CD)
                          |
            +-------------+--------------+
            |             |              |
        in-cluster     Spoke dev      Spoke QA / prod
            |             |              |
       Same API        Remote API      Remote API
```

**OPEN:** Full live spoke list is not established; inventory examples include platform and Fabric targets such as `pss-fabric-nonprod-dev`. The distinction between logical Hub/order-portal naming and physical clusters is central to troubleshooting.

### 10.4 Hub registration and bootstrap workflows

**A. `argocd-bootstrap.yml`:** Select hub → resolve `hub-clusters.yaml` → Azure login → `az aks get-credentials`/kubelogin as needed → create namespace → apply Argo installation overlay → wait for components → configure repo access → apply root/bootstrap Application. **[S6]**

**B. `argocd-manage-clusters.yml`:** Choose register/deregister and hub/spoke → resolve inventory → authenticate to spoke → create `argocd-manager` ServiceAccount/permissions and token/CA/server access as described → create Argo CD cluster Secret on hub → Argo now has that spoke destination. Deregister reverses the association. **[S6]**

**C. `sync-cluster-target-options.yml`:** Read `hub-clusters.yaml` and `spoke-cluster.yaml`, run `sync_target_options.py`, update `workflow_dispatch` dropdown choices and open PR for review. **[S6]**

**D. `argocd-create-application.yml` / `argocd-create-namespace.yml`:** Mentioned in later learning conversation as automation for application and namespace setup; their exact inputs/operations are **not sufficiently validated** by accessible text excerpts. **[CONVERSATION/OPEN]**

### 10.5 Root app, AppProject, ApplicationSet, Application

```text
Initial bootstrap (GitHub Actions)
              |
         root Application
              |
         kustomization.yaml
              |
       +------+------+
       |             |
   AppProjects   ApplicationSets
   permissions     generate Apps
       |             |
       +------+------+
              |
           Applications
              |
     Git source → destination cluster/namespace
              |
         Kubernetes resources
```

| Concept | Practical purpose |
|---|---|
| Root Application / App of Apps | Seed configuration that allows Argo to manage its own child projects/app definitions |
| AppProject | Constrain allowed source repositories, clusters, namespaces and resource types |
| ApplicationSet | Generate many Applications using generators and template logic |
| Application | Bind a Git/chart/Kustomize source and revision to a Kubernetes destination |
| Sync | Bring live resources toward desired state; auto or manual based on policy |
| Health | Evaluate workload/resource health, which is different from sync state |
| Registered cluster Secret | Supplies a remote Kubernetes API destination and credentials/trust material |

**[S6]**

### 10.6 Installation overlays and access controls

Described overlay areas include:

- Argo install using upstream manifests (one conversation notes Argo CD **v3.4.4**), with separate **test/nonprod** overlays; treat version as a conversation snapshot, not a currently verified release. **[CONVERSATION]**
- `argocd-cm` configuration, `argocd-rbac-cm` authorization, Argo server Service patch, node-pool scheduling patch. **[S6]**
- Nonprod features discussed: Keycloak OIDC integration, Azure Key Vault CSI/user-assigned identity, custom trust/CA material, Istio subpath `/argocd`, dedicated Argo pool. Test overlay discussed as local RBAC/system pool/ClusterIP and port-forward. **[CONVERSATION]**
- Internal Azure Load Balancer and private-network route to Argo UI/API in the documented nonprod environment. **[S6]**
- Bootstrapping root Application may require at least one manual sync. **[S6]**

### 10.7 Manual vs automated synchronization: important nuance

One Argo repository README snapshot said **auto-sync is disabled by design** for a controlled Argo configuration, whereas the separate GitHub `cd-argocd-promotion.yml` explicitly coordinates sync upon environment-branch push, and the original KT says merge triggers deployment. These statements can coexist: an Application can have automated sync disabled while **GitHub Actions requests an explicit sync**. **[S1, S6, S7]**

Do not assert that every Argo Application automatically synchronizes simply because Git changes. For an exact Application, inspect `spec.syncPolicy.automated`, the deployment workflow triggers, and the Argo history/events.

### 10.8 Typical access failure chain

```text
Argo cannot connect to remote AKS?
  1. Inventory points to correct cluster/API endpoint?
  2. Hub/runner can resolve private DNS?
  3. Network route, NSG/firewall, peering and private endpoint reachable?
  4. CA/TLS trust and certificate validation correct?
  5. Cluster Secret exists and credential not expired?
  6. Kubernetes ServiceAccount/ClusterRoleBinding has privileges?
  7. Argo AppProject permits source and destination?
  8. Application path/revision valid and Kustomize renders?
```

**[S6]**

## 11. Istio service mesh, ingress and request routing

### 11.1 Infrastructure layer vs GitOps routing layer

The `AKS-002` Terragrunt source snapshot enabled the AKS-managed Istio integration:

```hcl
service_mesh_profile = {
  mode                             = "Istio"
  istio_revisions                  = ["asm-1-29"]
  external_ingress_gateway_enabled = false
  internal_ingress_gateway_enabled = true
}
```

**[S5]**

The GitOps repo's Istio resources define **how to use that ingress**. These are separate responsibilities:

```text
AKS/Terragrunt: enable managed Istio + internal gateway workload
                                     |
Kustomize/GitOps: create Gateway + VirtualService rules
                                     |
                   Ingress receives request and routes it
```

**OPEN:** Live service mesh revision, sidecar/ambient adoption per namespace, outbound policies, PeerAuthentication and DestinationRules are not fully established by the available platform text. Having an Istio ingress gateway does **not by itself prove** that every backend Pod is part of a sidecar mesh.

### 11.2 Shared nonprod ingress endpoint

The GitOps README summarizes:

| Item | Source snapshot |
|---|---|
| Hostname | `orders.example.test` |
| Internal load-balancer IP | `10.47.180.223` |
| Azure ingress gateway name | `aks-istio-ingressgateway-internal` (underlying workload) |
| Istio Gateway object | `platform-ingress-gateway` in namespace `platform-ingress` |
| VirtualService | `platform-ingress-vs` in namespace `platform-ingress` |
| Selector on Gateway | `istio: aks-istio-ingressgateway-internal` |
| HTTPS | 443 |
| HTTP | 80, redirect toward HTTPS |
| TLS mode | `SIMPLE` (terminate client TLS at gateway) |
| Minimum/maximum TLS in source | TLS 1.2 / TLS 1.3 |
| Kubernetes TLS Secret | `tls-orders-example-test` in `aks-istio-ingress` |
| Application exposure pattern | One internal shared front door, path-based routing; no per-app load balancers |

**[S8, S9]**

### 11.3 Gateway and VirtualService are not interchangeable

- **Gateway:** Which ports, hosts, TLS settings, and workload selectors accept an incoming connection?
- **VirtualService:** Once accepted, which application Service should handle a request matching the host/path?
- **Kubernetes Service:** Stable service discovery/port mapping to Pod endpoints.
- **Deployment/Pod:** Actual application execution.

```text
Internal DNS -> 10.47.180.223
                    |
             HTTPS :443
                    |
      AKS-managed Istio ingress
             TLS termination
                    |
        platform-ingress-gateway
                    |
         platform-ingress-vs
                    |
              URI matching
                    |
           Kubernetes Service
                    |
                Ready Pod
```

### 11.4 Documented path table

| Request path/prefix | Documented result or target |
|---|---|
| `/` | Redirect to `/shell/` |
| `/shell` | Redirect to `/shell/` |
| `/shell/` | `order-portal-shell.frontend.svc.cluster.local:80` |
| `/shell-api/` | Rewrite toward `/` then `order-portal-shell-api.frontend.svc.cluster.local:80` |
| `/admin` | Redirect to `/admin/` |
| `/admin/` | `order-portal-admin-mfe.frontend.svc.cluster.local:80` |
| `/admin-api/` | Rewrite toward `/` then `order-portal-admin-api.frontend.svc.cluster.local:80` |
| `/agent` | Redirect to `/agent/` |
| `/agent/` | `order-portal-agent-mfe.frontend.svc.cluster.local:80` |
| `/agent-api/` | Rewrite toward `/` then `order-portal-agent-api.frontend.svc.cluster.local:80` |
| `/dashboard` | Redirect to `/dashboard/` |
| `/dashboard/` | `order-portal-dashboard-mfe.frontend.svc.cluster.local:80` |
| `/dashboard-api/` | Rewrite toward `/` then `order-portal-dashboard-api.frontend.svc.cluster.local:80` |
| `/keycloak` | `keycloak.keycloak.svc.cluster.local:80` |
| `/argocd` | `argocd-server.argocd.svc.cluster.local:80` |

**[S8]**

**Nuance:** A VirtualService may use prefix matches and rewrites; the table expresses the described intent, not a complete source-line reproduction of every route and match order. Redirect and rewrite behavior should be validated with `curl` and Istio resources.

### 11.5 TLS and back-end encryption boundaries

The README says the Gateway terminates external TLS and forwards HTTP to backend destinations. This demonstrates **client-to-gateway HTTPS**, but does not alone establish whether there is additional Envoy-to-Envoy mTLS on any mesh-injected backends. These are different security layers. **[S9]**

```text
Client --HTTPS/TLS--> Ingress gateway --HTTP request semantics--> Service
                                      |
                     Optional internal mesh security depends
                     on workload enrollment and mesh policies
```

### 11.6 Why certificates, DNS and hosts must agree

The shared hostname appears in DNS A record, Gateway `hosts`, VirtualService `hosts`, certificate SAN and Keycloak hostname settings. A change to only one component can cause hostname mismatch, 404/route miss, Keycloak redirect/cookie issues or TLS validation failure. **[S9]**

## 12. Azure Key Vault, Secrets Store CSI, certificates and TLS rotation

### 12.1 Two distinct secret-delivery paths

**Path A: App/backend secrets via Secrets Store CSI:**

```text
Azure Key Vault (secret object)
         |
AKS workload identity / managed identity (as configured)
         |
SecretProviderClass + Secrets Store CSI driver
         |
Mounted Pod file and/or synced Kubernetes Secret
         |
Application consumes secret
```

**[S1, S2, S3]**

**Path B: Platform HTTPS certificate via shared GitHub workflow:**

```text
Azure Key Vault certificate
vault: kv-ips-dev-westus-001
        |
pss_cf_shared_workflows
"Sync Key Vault Secrets To Kubernetes"
        |
AKS aks-platform-nonprod-westus-002
        |
Secret tls-orders-example-test
namespace aks-istio-ingress
        |
Istio Gateway credentialName
        |
Client-facing HTTPS
```

**[S9]**

**Critical:** These paths must not be conflated. The shared workflow is explicitly documented for the ingress TLS Secret. AKS CSI driver rotation settings are **not proof** that this ingress certificate follows CSI rotation. **[S5, S9]**

### 12.2 Certificate resource and Kubernetes Secret

- Key Vault can have a **certificate object** with policy/lifecycle and a related secret containing certificate material where exportability/policy permits.
- An Istio TLS credential generally uses a Kubernetes Secret of type `kubernetes.io/tls`, with certificate chain and private key as required.
- `credentialName` in the Gateway refers to the credential the ingress gateway is configured to load. **[S8, S9]**
- A Kubernetes `Secret` is namespaced. This platform's certificate Secret was documented in `aks-istio-ingress`, while the Gateway config object lives in `platform-ingress`. This is an intentional difference to investigate if implementing a new gateway.
- The certificate SAN must match `orders.example.test` (or an appropriately covering wildcard).

### 12.3 Shared workflow inputs in README

| Input | Documented value or meaning |
|---|---|
| `action` | `create` in the described workflow invocation |
| `keyvault_name` | `kv-ips-dev-westus-001` |
| `certificate_name` | **OPEN: exact source object name not established** |
| `secret_name` | `tls-orders-example-test` |
| `namespace` | `aks-istio-ingress` |
| `aks_resource_group` | `rg-ips-platform-nonprod-westus-001` |
| `aks_cluster_name` | `aks-platform-nonprod-westus-002` |
| `aks_subscription_id` | Referenced in original README, deliberately not copied here |

**[S9]**

### 12.4 AKS CSI rotation details

The `AKS-002` Terragrunt source included:

```hcl
key_vault_secrets_provider_config = {
  secret_rotation_enabled  = true
  secret_rotation_interval = "2m"
}
```

**[S5]**

This says CSI rotation was configured in the infrastructure definition; it does not guarantee every mounted file/consuming process reloads promptly or that all Kubernetes Secrets are created through this path. Application restart/reload semantics and sync settings matter.

### 12.5 Certificate renewal operational checklist

1. Confirm affected hostname, certificate SAN, issuing CA, expiration, Key Vault certificate name and current Secret issuer/serial/expiry. **PLANNED**.
2. Confirm whether the source certificate is rotated through Key Vault policy/CA renewal or imported manually, and who approves it. **OPEN**.
3. Verify source certificate/new version and full chain before distributing.
4. Run approved shared sync workflow against correct AKS namespace/Secret, not by manually copying private-key text into Git.
5. Verify Kubernetes TLS Secret update using metadata/certificate inspection without dumping private key.
6. Verify Istio ingress gateway picked up new credential (SDS/config and served cert), and HTTP→HTTPS redirect/host match.
7. Validate an actual client TLS handshake through internal DNS/VNet path.
8. Preserve audit evidence and rollback/recovery plan.

The user's previous-company renewal technique used `Add-AzKeyVaultCertificate` to initiate renewal with an updated policy, followed by `Get-AzKeyVaultCertificateOperation` to inspect status. This is useful **prior experience**, **not proof of the current company's renewal workflow**. **[CONVERSATION]**

**Safe example, not executed:**

```bash
kubectl -n aks-istio-ingress get secret tls-orders-example-test
kubectl -n platform-ingress get gateways,virtualservices
```

**EXAMPLE expected output shape:**

```text
NAME                                    TYPE                DATA
 tls-orders-example-test     kubernetes.io/tls   2
```

The actual live command requires authorized cluster access. Prefer exact internal access/runbook requirements over treating sample output as validation.

## 13. Keycloak identity and application security boundaries

### 13.1 Authentication vs authorization

- **Authentication:** Verify *who* the user is (login via Keycloak/OIDC).
- **Authorization:** Decide *what the user may do* (roles such as administrator, contributor, read-only).
- **Kubernetes ServiceAccount:** Identity of a Kubernetes Pod to the Kubernetes API and potentially an input to cloud workload identity.
- **Azure user-assigned managed identity:** Cloud principal for Azure resource access; a different concept from Keycloak user login.

**[S1, S2, S3]**

### 13.2 End-user login and role path

```text
Browser -> order-portal Shell -> Keycloak login/OIDC
                                 |
                              User role
                       admin/contributor/read
                                 |
                        Authorized UI/API access
```

The KT reported that the Shell portal shows modules depending on the authenticated user's permissions. Details such as OIDC client IDs, scopes, redirect URIs and token validation logic are **not shown sufficiently to hardcode in this guide**.

### 13.3 Keycloak reverse proxy configuration

The documented README summarized settings including:

```text
KC_HTTP_ENABLED=true
KC_PROXY_HEADERS=xforwarded
KC_HOSTNAME=<shared-hostname>
KC_HOSTNAME_STRICT=true
```

**[S9]**

Because external TLS terminates at Istio, Keycloak needs consistent public hostname/scheme awareness through trusted proxy headers. Do not blindly copy `KC_PROXY_HEADERS` or HTTP enablement outside the trusted gateway topology.

### 13.4 Keycloak data and health

Keycloak is a StatefulSet but the underlying durable authentication database in this design is an **external Azure PostgreSQL Flexible Server**. The headless Service supports peer/discovery patterns; readiness/liveness/startup checks protect safe use during initialization/restarts. **[S2, S3]**

### 13.5 Security boundary inventory

| Boundary | Mechanism/source understanding | OPEN verification |
|---|---|---|
| Internet/user → platform | Internal DNS + internal Azure ILB + TLS terminating Istio Gateway | Corporate route and external exposure posture |
| User login | Keycloak/OIDC roles | Clients, secrets, redirect URIs, token verification |
| App → Key Vault | CSI identity/SecretProviderClass references | Actual UAMI/FIC/RBAC wiring per workload |
| App → PostgreSQL | Private delegated subnet/private DNS | Current firewall/DNS/driver and encryption configuration |
| AKS Pod → Node | Requests/limits, selectors, taints/tolerations | Real node allocatable and scheduling events |
| Network between Pods | NetworkPolicy + possible Istio policy | Effective CNI policy and mesh enforcement |
| Deployment repo → target | GitHub approvals, Argo AppProjects, Kubernetes RBAC | Actual CODEOWNERS and GitHub Environment rules |

## 14. Platform tasks, learning topics, and operational ownership

### 14.1 Work/task families mentioned in KE discussions

| Area | Discussed task or work item | Operational questions to establish before changes |
|---|---|---|
| TLS/certificates | SSL certificates for Kubernetes/ingress | Current cert issuer/expiry, Key Vault object, sync workflow, TLS Secret, DNS SAN, rollback |
| Keycloak | Installation/config/health/DB | OIDC config, probes, PDB, node pool, DB migration/backup, secrets |
| AKS | Cluster and workload namespaces/node pools | Who owns pool and Kustomize changes, desired-vs-live, capacity |
| Istio ingress | Shared HTTPS Gateway + routing | Host/path ownership, gateway selector, Service ports, TLS termination |
| NetworkPolicy | Namespace/app traffic control | Default-deny behavior, allow lists, DNS/identity/health dependencies |
| SecretProviderClass | App secrets from Key Vault | Identity auth path, vault RBAC, mount vs synced Secret, rotation |
| GitHub Actions | Build/promotion/scan workflows | Reusable workflow version, runner labels, gates, approvals, credential scope |
| Argo CD | Application sync, bootstrap, promotion | Source/revision, AppProject, destination, sync mode, diff, rollback |
| Storage/PostgreSQL/Databricks | Platform data resources | Managed identity, network, backup, consumers and dependencies |
| Identity | UAMI, Workload Identity, RBAC | Which principal, FIC subject, least privilege, namespace boundaries |
| Self-service platform | Request-driven provisioning/operations | Templates, approval, durable orchestration, audit, failure handling |

**[S1–S10, KE project conversations]**

### 14.2 Operational learning priorities from chats

Topics repeatedly raised: Terraform/Terragrunt hierarchy and modules; Azure and Kubernetes networking; certificates, DNS and HTTPS; Keycloak; Argo CD and Kustomize; GitHub Actions; Helm; Docker/WSL2; Istio Gateway and service mesh; Kubernetes Services/headless Services; liveness/readiness/startup probes; storage, SQL/relational schemas and migration; Workload Identity/OIDC; dynamic ARC runners; secrets; observability vs monitoring; DR/runbooks; Azure Durable Functions.

### 14.3 First-90-days / system-knowledge-map idea

The user proposed a durable personal knowledge structure with: People, Applications, Azure Subscriptions/Resource Groups/Networking/Compute/Storage/Security, CI/CD, IaC, Kubernetes, Monitoring, Security and Runbooks. This document serves as a cross-topic platform snapshot, **not** a replacement for live owner/contact lists or secure credentials vaults. **[CONVERSATION]**

## 15. Separate KE workstream: GitHub ARC elastic runners on AKS

> This section comes predominantly from **prior project conversation context (Sep–Oct 2026)**, rather than the ten uploaded KT text files. It is not evidence that the currently deployed ARC system matches every proposal. Keep **observed**, **proposed**, and **open** distinctions.

### 15.1 Workstream goal

Provide elastic, self-hosted GitHub Actions runner capacity on AKS, using **Actions Runner Controller (ARC)** and ephemeral runner Pods. Achieve safe scale, differentiated workloads, cloud auth without hardcoded cloud credentials, team/environment isolation and enterprise hardened runner images. The runner platform is not the same cluster/repo path as the order-portal application's AKS-002 cluster unless explicitly connected.

### 15.2 Separate ARC POC infrastructure

A later conversation records a user-shared Azure context:

| Item | ARC POC snapshot |
|---|---|
| Tenant | Enterprise/Honeywell tenant (GUID omitted) |
| Subscription display name | `AZU-IA-PSS-VCE-WF1-N` |
| Resource group | `RG-DEVOPS-PSS-ELASTIC-NONPROD-WESTUS` |
| AKS | `aks-runners-poc-westus-001` |
| Region | West US |
| Kubernetes version | `1.35.8` in user-shared portal data |
| Private AKS API | Reported enabled |
| OIDC issuer | Reported enabled in inspection |
| Local POC tooling observation | Kubeconfig merged successfully, `kubectl` missing from the inspected client at the time |
| Workload Identity enabled on AKS | **OPEN at that specific inspection**; earlier chats had stated it was already available elsewhere |

**[CONVERSATION snapshot, Oct 7]**

Do not confuse this POC with `aks-platform-nonprod-westus-002`, which is an application/platform AKS cluster. Neither's Kubernetes version should be assumed to be the other's.

### 15.3 ARC runtime chain

```text
GitHub Actions job: runs-on custom runner label
                     |
         ARC AutoscalingListener
                     |
            AutoscalingRunnerSet
                     |
             EphemeralRunnerSet
                     |
               EphemeralRunner
                     |
          Ephemeral Kubernetes Runner Pod
                     |
             nodeSelector / pool
                     |
             AKS worker / autoscaler
                     |
              Job execution; Pod exits
```

ARC scales **runner Pods** in response to demand; AKS Cluster Autoscaler independently scales **worker nodes** when capacity is insufficient. They are different control loops. **[CONVERSATION]**

### 15.4 Helm/GitOps files from previous chats

Described in `pss_cf_mod_gitops/base/pss-cf-mod-arc/helm-values/`:

```text
controller-values.yaml
runner-common-values.yaml
runner-tiers/
  small.yaml
  medium.yaml
```

The design uses one ARC controller chart in `arc-system` and distinct `gha-runner-scale-set` Helm releases for runner tiers, initially within `arc-runners`. The tier configurations were described approximately as:

| Tier | Scale set/Helm release | Runner scale | Pool/selector |
|---|---|---|---|
| Small | `order-portal-k8s-small` | min 0, max 6 | `runsmall` / small runner nodepool; associated `github-runner-small` workload label |
| Medium | `order-portal-k8s-medium` | min 0, max 3 | `runmedium` / medium runner nodepool; associated `github-runner-medium` workload label |

Sources discussed `gha-runner-scale-set` chart `0.14.2`, DinD (`dind`) runner mode, GitHub target `HON-IA/elastic_runners_arc_poc`, `arc-github-secret`, runner image and label-based `runs-on` routing. Treat names/version as specific snapshot, not necessarily current rollout. **[CONVERSATION]**

### 15.5 Runner identity problem: GitHub OIDC federation

Earlier Azure sign-in error: **`AADSTS700213: No matching federated identity record found`**. The actual GitHub Enterprise OIDC `sub` included immutable organization/repository numeric IDs, while the configured federated credential used a simpler owner/repo path string. Azure federation requires the configured issuer/audience/subject to match the presented identity attributes exactly. **[CONVERSATION]**

Possible resolution for **GitHub's OIDC federation path**: update the Azure UAMI federated credential to match the real token subject. The user later decided to **investigate AKS Workload Identity with a Kubernetes ServiceAccount and UAMI** as a distinct strategy, avoiding dependence on that GitHub job-token subject match for workloads running as Pods.

**Do not conflate:**

```text
GitHub job OIDC token --------> Azure FIC trusting GitHub issuer

Kubernetes service account --> AKS OIDC issuer --> Azure FIC trusting AKS issuer
```

Both may eventually obtain Azure access tokens for a UAMI, but they have **different token issuers and subject formats**.

### 15.6 Workload Identity target design

```text
Runner Pod
   |
Pod label azure.workload.identity/use=true (where required)
   |
Kubernetes ServiceAccount, annotated with UAMI client ID
   |
AKS OIDC issuer signs projected ServiceAccount token
   |
Entra federated identity credential:
  subject = system:serviceaccount:<runner-namespace>:<serviceaccount-name>
   |
User-assigned managed identity
   |
Azure RBAC on least-privileged resources
   |
Key Vault / Storage / other approved target
```

**[CONVERSATION design]**

Azure access requirements discussed include Key Vault secrets access, Storage Blob Contributor where necessary, and database permissions **only if actually needed**. Exact role assignments are **OPEN**. No per-Pod UAMI should be created merely because every ephemeral Pod is unique; a shared ServiceAccount/UAMI boundary can represent a team/environment workload group.

### 15.7 Namespace isolation proposal

The accepted architectural direction in chats was **namespace-per-team or environment**, preserving an existing scale-set path while introducing independent namespaces/scale sets:

```text
arc-system       one ARC controller
     |
     +---- arc-runners        existing/default tier sets
     +---- dev-runners        dev team sets
     +---- devops-runners     DevOps team sets
     +---- ...               later QA/prod as needed
```

Each team/environment boundary should have its own RunnerScaleSet, runner ServiceAccount, UAMI/FIC, Kubernetes RBAC and cloud permissions. Runner size tiers can share node-pool classes where security/scheduling permits. Workflows select the intended runner through `runs-on` labels/scale-set names. **[CONVERSATION target, not necessarily deployed]**

A key configuration issue was a controller setting:

```yaml
watchSingleNamespace: arc-runners
```

For a multi-namespace controller, the earlier design called for removing/changing this restriction **after verifying chart semantics and current release behavior**, so the controller can watch `arc-runners`, `dev-runners`, and `devops-runners`. **[CONVERSATION]**

### 15.8 Security policy for runner Pods

A `deny-imds` NetworkPolicy in `arc-runners` was discussed to prevent runner Pods from contacting link-local Azure IMDS at `169.254.169.254/32`, reinforcing the Workload Identity design. **[CONVERSATION]**

**Caution:** Kubernetes NetworkPolicy enforcement depends on CNI; IPBlock/except handling and access to node metadata may require platform-specific validation. A single YAML rule is not proof that IMDS is inaccessible. Test permitted egress (DNS, GitHub, ACR, Azure identity, package feeds) as well as denied metadata routes.

### 15.9 ARC rollout/testing tasks and blockers

- Preserve existing `order-portal-k8s-small` and medium workloads during namespace/team migration.
- Separate controller and runner-scale-set Helm releases, and do not confuse a release chart upgrade with a controller update.
- Verify `helm template`, AutoscalingRunnerSet, EphemeralRunnerSet, runner Pod, SA annotation and injected token env/volume as permitted.
- Run sample manual workflow with correct `runs-on`, plus concurrency and fallback tests.
- A GitHub PAT/secret `403` and Git/live drift were mentioned as obstacles in some snapshots; actual current blocker needs revalidation.
- Earlier preference: manual `kubectl`/Helm pilot before Argo changes; later work involved GitOps/common Helm values. Treat these as **phased decisions, not contradictory commands to execute simultaneously**.
- Earlier instruction preferred **PowerShell** for Azure/Kubernetes operational commands where feasible.

## 16. Separate runner workstream: golden image factory and hardening

### 16.1 Desired artifact

One enterprise-approved **golden ARC runner image**, built through the organization's controlled process rather than importing or laptop-pushing an existing image. Prior conversations explicitly rejected direct ACR import or copying/pushing from the engineer's laptop. **[CONVERSATION]**

Enterprise components discussed for the image: Chef, Tanium, Microsoft Defender, Qualys, Splunk, and Domain Join requirements (the technical method for domain membership inside ephemeral containers is **OPEN**). The user wanted the required components **inside the final runner image**, not a disconnected second image. **[CONVERSATION]**

### 16.2 Proposed factory flow

```text
GitHub Actions pipeline
       |
    Packer
       |
Temporary Azure VM / enterprise-configured build environment
       |
Agent/security setup and compliance checks
       |
      Trivy / scan gate
       |
Docker build of final runner image
       |
Honeywell Azure Container Registry
       |
ARC runner tier Helm values reference pinned artifact
```

The prior conversation attributed this factory pattern to an internal colleague's implementation. Treat as design/process summary until source repo and workflow run evidence are reviewed. **[CONVERSATION]**

### 16.3 Runner process security wrapper

A later accepted design was to start a custom entrypoint from the ARC runner template:

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 027
ulimit -c 0
exec /home/runner/run.sh "$@"
```

Configured executable path discussed: `/usr/local/bin/runner-entrypoint.sh`. The runner Pod must actually use this command or `umask`/core-dump settings will not affect its process tree. **[CONVERSATION accepted design]**

**Expected behavior, not a live validation:** A `umask 027` typically results in new files with effective default `640` and directories `750` when programs request conventional `666`/`777`; programs may override permissions. `ulimit -c 0` disables ordinary process core dumps for that execution context. Helm values and the actual runner Pod process/permissions must be tested.

### 16.4 Validation plan

1. Build/publish final golden image via authorized factory, record digest and scan reports.
2. Run container-level entrypoint/permission test.
3. Render small/medium scale-set charts with shared values and verify expected command/image settings.
4. Upgrade planned runner releases only, not the ARC controller by accident.
5. Run a real GitHub job and validate image digest, environment, permissions, identity and cleanup.
6. Verify security agents' behavior, outbound connectivity, resource overhead and supportability of ephemeral Pods.

**OPEN:** Actual validated golden-image digest, agent compatibility/support statements, compliance results, Domain Join behavior, scan gate thresholds and production promotion status.

## 17. Self-service portal and Azure Durable Functions concept

Induction discussed adding a **self-service portal** capability as a dashboard/module in the broader platform. The concept is that users request standard infrastructure/DevOps actions through a controlled interface rather than filing ad hoc tickets or running arbitrary scripts. **[CONVERSATION]**

A proposed architectural flow (not a deployed implementation):

```text
order-portal dashboard / self-service UI
             |
          User request
             |
      HTTP API / request validator
             |
  Durable Functions orchestration (stateful coordination)
             |
    +--------+---------+-----------+
    |                  |           |
 GitHub/repo       Template       Security/approval
 preparation       selection      verification
    |                  |           |
    +------------------+-----------+
             |
        Auditable execution
             |
  GitHub PR / workflow or approved provisioning operation
             |
       Poll status, errors, retries
             |
       Final user-facing result
```

**Key architecture point:** GitHub, Template and Security are **logical responsibilities**, not necessarily three separate Azure Functions; one orchestration can call activity Functions and external APIs. This was a learning/PoC discussion, not a confirmed work product.

**Open design questions:** Request catalog, ownership, input schema, approval authority, per-request identity, idempotency, retries, secrets, RBAC, long-running process checkpoints, audit and cost controls. Do not state that a Durable Functions POC was deployed based on conversation alone.

## 18. Local learning project: Terragrunt → Kubernetes → Argo CD → Istio (+ optional LocalStack)

### 18.1 Explicit user goals and constraints

- Learn by **creating real resources and observing behavior**, not merely reading explanations.
- Start with **Terragrunt fundamentals**, then move to **Argo CD**, then consider **service mesh/Istio**. Kubernetes remains the shared underlying cluster and learning substrate.
- Later experiment with hub/spoke and simulate enterprise patterns once the basics are understood.
- An **existing Minikube** setup is already on the user's Windows laptop, reported by the user; current health/status not verified in this document.
- Laptop reportedly **16 GB RAM** and approximately **1 TB storage** (user estimates). Storage is sufficient for many images, but RAM/CPU contention matters for Minikube + Argo + Istio + LocalStack simultaneously.
- User was discussing the plan **on mobile**, without laptop in hand; no machine-executed deployment was requested/available at that moment.
- Use **Codex** to create and validate repository content as implementation assistant; let the user study design, review commands, and choose when to apply on a connected machine.
- User considered **LocalStack**, to learn AWS resources locally, but did **not** decide to make it mandatory for phase 1.
- User wants **simple fundamentals first**, not an immediate multi-cluster enterprise replica.

**[CONVERSATION, Oct 10]**

### 18.2 Recommended learning sequence: progressive complexity

| Phase | Build target | Key learning | Success evidence |
|---|---|---|---|
| 0 | Tool/preflight and inspect existing Minikube | `kubectl` contexts, Docker/WSL, resource budgets | `minikube status`, `kubectl get nodes`, available memory |
| 1 | Minimal Terraform module creates **Kubernetes namespace** | Providers, variables, resource lifecycle, state, plan vs apply | Namespace exists; Terraform state reflects it; destroy is safe |
| 2 | Wrap namespace module using **Terragrunt** | `root.hcl`, `common.hcl`, `env.hcl`, `project.hcl`, includes, inputs, module source | Plan output and inherited inputs clearly explained |
| 3 | Add another module (ConfigMap/ServiceAccount or local AWS resource later) | Module composition, dependencies, DRY configuration | Isolated state and dependency ordering |
| 4 | Deploy one simple API and UI (direct Kubernetes first) | Deployment, Pod, Service, ConfigMap, readiness | Working in-cluster and port-forward HTTP |
| 5 | Install **Argo CD** in Minikube and connect a personal Git repo | Application, source/path/destination, diff/sync/drift/health | `Synced/Healthy`, verified Git change applied |
| 6 | Introduce Kustomize base/overlays | Environment differences, image tags | Dev/QA overlays render distinctly |
| 7 | Install **Istio** once memory permits | Gateway, VirtualService, DestinationRule, mTLS and path routing | Host/path calls succeed; controlled traffic experiment |
| 8 | Optional **LocalStack** for S3/SQS | AWS provider endpoints, Terraform AWS resources, service emulator limits | Bucket/queue via emulated API, not standalone "S3 Pod" |
| 9 | Advanced architecture | Hub/spoke, multiple clusters, Apps of Apps/AppSets, policies/security | Controlled multi-cluster GitOps exercise |

### 18.3 How LocalStack fits without confusing layers

**LocalStack** emulates selected **AWS service APIs**. It is not a Kubernetes cluster, nor does a fake AWS S3 bucket become a Kubernetes Pod. It can run as a Docker container or a deployment in Minikube, and Terraform's AWS provider may be configured to use its local endpoints, subject to the LocalStack edition/version's supported services and authentication/licensing requirements.

```text
Codex / human
      |
 Terragrunt/Terraform
      |
  AWS Terraform provider configured with LOCAL endpoints
      |
 LocalStack process/Pod in Minikube
      |
 Emulated S3 bucket / SQS queue

Separate but connected:
 Minikube Kubernetes API -> Namespace / app Deployment / Services
 Argo CD -> GitOps desired Kubernetes resources
```

**Recommendation:** Keep **LocalStack optional for later** to avoid conflating AWS emulation with learning the Terragrunt/Terraform fundamentals. A Kubernetes namespace is a cheap first resource. Later an S3/SQS example can teach provider endpoints, fake cloud resources, dependencies and integration with an in-cluster app.

**Important:** The conversation mentioned possible LocalStack token/account requirements in 2026, but no fresh license/docs verification was performed for this knowledge-base export. Confirm current edition and supported APIs before scripting the installation.

### 18.4 Codex implementation agreement

Codex should:

- Generate clear modules/config, explanatory README, expected outputs, tests and troubleshooting.
- Keep changes small and reviewable, preferably one learning stage per PR.
- Avoid automatically applying to company subscriptions/clusters or unknown kube contexts.
- Use a personal/private lab repo with **no employer source, screenshots, internal hostnames, certificates, account IDs or secrets**.
- Explain `why` and ask for checkpoint approval before expensive/irreversible actions.
- Run only within an authorized execution environment. Cloud Codex cannot silently reach the user's Minikube on a laptop that is powered off/offline.
- Record `PLANNED`, `EXECUTED`, `FAILED`, and `VERIFIED` separately.

The user remains the architect and learner; Codex is a controlled pair-programmer, not an unreviewed autonomous production operator.

### 18.5 Existing order-processing-lab draft: important correction

A prior assistant generated a **separate starter project** named `order-processing-local-platform` containing 29 source/guide files and a ZIP archive, including:

```text
order-processing-local-platform/
+-- README.md
+-- iac/       Terragrunt + Terraform module for Kind cluster
+-- k8s/       frontend/backend Deployments and Kustomize
+-- argocd/    example Argo CD Application
+-- mesh/      Istio Gateway/VirtualService/DestinationRule
+-- experiments/canary/
+-- scripts/   prereq and verification helpers
```

**EXECUTED in this documentation session:** The generated starter's file tree and `README.md` were inspected locally. **NOT EXECUTED:** Provisioning Kind/Minikube, installing Argo CD/Istio/LocalStack, applying Terraform on the user's laptop, or triggering Codex against the user's laptop.

**Decision change:** That draft used **Kind** and attempted to provision a new cluster. The later conversation established **Minikube already exists** and the user wants to start with Terragrunt-managed resources **inside Minikube**, so the Kind-first starter is an **older, not-yet-aligned draft**, not the chosen final phase-1 implementation. It can be reused selectively for concepts/config, but **do not automatically run its Kind `apply`**.

### 18.6 Proposed small learning repository

```text
local-platform-learning/
+-- README.md
+-- docs/
|   +-- 01-terraform-fundamentals.md
|   +-- 02-terragrunt-fundamentals.md
|   +-- 03-argocd-fundamentals.md
+-- iac/
|   +-- modules/
|   |   +-- k8s-namespace/
|   |       +-- main.tf
|   |       +-- variables.tf
|   |       +-- outputs.tf
|   +-- live/
|       +-- local/
|           +-- root.hcl
|           +-- common.hcl
|           +-- project.hcl
|           +-- env.hcl
|           +-- namespaces/
|               +-- platform-lab/
|                   +-- terragrunt.hcl
+-- k8s/           (later: app manifests and overlays)
+-- argocd/        (later: bootstrap and Application)
+-- istio/         (later)
+-- localstack/    (optional, later)
+-- tests/
```

**Proposed, not yet generated.** Start with a namespace only; a Kubernetes ServiceAccount or ConfigMap can be second. When Argo CD starts managing application manifests, assign clear ownership so Terraform does not fight Argo over the same resource.

### 18.7 Suggested laptop resource discipline

On a ~16 GB machine, start Minikube at modest CPU/memory, avoid multiple Kubernetes distributions running simultaneously, and add Argo CD/Istio/LocalStack incrementally. Example preflight:

```bash
minikube status
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -A
```

**EXAMPLE healthy output shape:**

```text
NAME       STATUS   ROLES
minikube   Ready    control-plane
```

**Failure example:** `The connection to the server ... was refused` means first check Minikube state/context/driver, not Terragrunt HCL. **No commands above were executed on the user's machine for this summary.**

## 19. Practical operations and troubleshooting playbooks

> Examples below are **read-only or generic illustrative commands unless clearly stated otherwise**. Use the correct approved account, kube context, authorization and change procedure. Commands were **not run against company infrastructure in this export**.

### 19.1 End-to-end image deployment check

**Scenario:** Developer says "New Agent API image is built, please deploy nonprod," but users still see old behavior.

| Checkpoint | Evidence to seek | Possible fault |
|---|---|---|
| 1. Build | Source workflow run ID and SHA | No CI run, test/build failure |
| 2. Registry | Image and expected immutable tag/digest exists in ACR | Push failure, wrong registry/permissions |
| 3. GitOps | Overlay's `newName/newTag` and branch | Incorrect tag, wrong branch, missing Kustomize reference |
| 4. PR gate | OPA, Kustomize, dry-run results | Policy/schema/render failure |
| 5. Review | CODEOWNERS and protected branch approval | Approval pending, wrong target branch |
| 6. CD plan | `has_changes`, selected Application, changed workloads | Git diff didn't detect intended change |
| 7. Argo | `OutOfSync`/`Synced`; health, revision, Application source | Wrong repo/path/revision, sync blocked |
| 8. Kubernetes | Deployment, ReplicaSet, Pod image and events | `ImagePullBackOff`, Pending, rollout error |
| 9. Runtime | readiness/liveness logs and dependencies | Crash, application config or DB/Key Vault error |
| 10. Access | Service selectors and VirtualService rules | No ready endpoints, wrong host/path/port |
| 11. Identity | Keycloak login/roles | RBAC/OIDC/client problem unrelated to rollout |

**[S1, S2, S7, S8]**

**EXAMPLE read-only commands:**

```bash
kubectl config current-context
kubectl -n frontend get deploy,pods,svc
kubectl -n frontend describe deploy order-portal-agent-api
kubectl -n frontend get pods -o wide
kubectl -n platform-ingress get gateways,virtualservices
```

**EXAMPLE result interpretations:**

```text
Deployment updated image, Pods Ready: Kubernetes rollout likely succeeded.
Deployment updated image, Pods ImagePullBackOff: check ACR image and pull authorization.
Pods Ready, endpoint 503: inspect Service endpoints / Istio route and destination.
Argo OutOfSync: desired Git differs from live, or sync not performed/permitted.
```

No sample output is a claim about current deployment health.

### 19.2 `Pending` Pod diagnosis

```text
Pod Pending
  |-- No suitable node capacity? requests / node allocatable
  |-- nodeSelector mismatch? label `agentpool=...`
  |-- Taint not tolerated? dedicated pool
  |-- PDB/eviction? check scenario before assuming scheduling cause
  |-- PVC / scheduling topology issues?
  |-- Admission policy or quota?
  +-- Events in `kubectl describe pod` determine next branch
```

Read-only commands:

```bash
kubectl -n keycloak describe pod keycloak-0
kubectl get nodes --show-labels
kubectl describe node <node-name>
```

**EXAMPLE scheduler event:** `0/4 nodes are available: node(s) had untolerated taint` suggests checking Pod tolerations and node taints. Placeholder `<node-name>` must be replaced.

### 19.3 `CrashLoopBackOff` vs probes

- **Container process exits:** Get current and previous logs; check startup command, secrets, permissions, DB connectivity and OOM events.
- **Readiness failing:** App runs but doesn't accept Service traffic; check health dependency and actual request path/port.
- **Liveness failing:** kubelet may restart the container; avoid a probe that demands dependencies which are routinely unavailable.
- **Startup failing:** Allow time for initialization, then inspect real setup failures.

```bash
kubectl -n keycloak get pods
kubectl -n keycloak describe pod keycloak-0
kubectl -n keycloak logs keycloak-0 --previous
```

**EXAMPLE:** If Keycloak becomes `Ready` only after PostgreSQL responds, a database/network issue may present as readiness failure. The exact probes and timeouts are source-specific, not a universal diagnosis.

### 19.4 Argo CD shows `OutOfSync`, `Degraded`, or error

```text
OutOfSync
  Check: Git revision/source path/target namespace, auto/manual sync policy,
         Kustomize output, live drift, resource tracking, hook and diff settings.

Synced + Degraded
  Check: K8s resources exist but aren't healthy: Pod readiness, image pull,
         rollout, probes, dependencies, Services.

ComparisonError / Unknown
  Check: repo credentials, network/DNS, Kustomize render/CRD availability,
         registered cluster API/TLS trust.
```

**Argo CD is not automatically at fault** when a private spoke cluster is unreachable. Start with DNS/private connectivity, CA and credentials and Kubernetes RBAC. **[S6]**

### 19.5 Shared HTTPS gateway troubleshooting

```text
Browser / curl fails
  |
  +-- DNS resolves to expected internal load-balancer IP?
  +-- Corporate/VNet path reaches 443?
  +-- TLS certificate SAN/expiry/trust valid?
  +-- Gateway selector matches installed ingress workload?
  +-- Gateway & VirtualService hosts match request Host?
  +-- VirtualService path precedence and rewrite correct?
  +-- Kubernetes Service destination name/namespace/port correct?
  +-- Service selector has Ready endpoints?
  +-- Backend requires Keycloak/DB/Key Vault correctly configured?
```

**EXAMPLE:** A request for `/admin/` reaching the Admin MFE Service but returning an upstream 503 is a different layer from a TLS SAN error encountered before HTTP routing. **[S8, S9]**

### 19.6 Key Vault certificate renewal investigation

Evidence to collect without exposing secret values:

| Layer | What to validate |
|---|---|
| Key Vault | Correct cert object/version, policy/issuer, expiry/SAN, valid full chain |
| Automation | Authorized `Sync Key Vault Secrets To Kubernetes` invocation and run result |
| AKS | Namespace, TLS Secret type, updated certificate metadata |
| Istio | CredentialName points to Secret and ingress gateway actually serves new version |
| DNS | Internal hostname resolves to intended gateway IP |
| Client | HTTPS request validates chain, hostname and expiration |

**OPEN:** Whether there is a formal cert renewal owner/on-call, automatic vs manual renewal policy, rotation impact on gateway, and documented rollback.

### 19.7 Azure identity/AADSTS700213 runner diagnosis

```text
Token acquisition failed
  |
  +-- Which path? GitHub OIDC vs AKS ServiceAccount OIDC?
  +-- Token issuer and audience match Azure FIC?
  +-- `sub` exact string matches FIC? (watch immutable numeric IDs)
  +-- FIC attached to the correct UAMI?
  +-- Pod SA annotation and projected token correct? (AKS path)
  +-- Pod uses intended identity credentials rather than IMDS fallback?
  +-- Azure RBAC permits the target data-plane action?
  +-- Private DNS/network permits Entra/Azure service access?
```

**Do not** respond to AADSTS700213 by broadly granting Contributor to the entire subscription; federation validation and service authorization are separate checks. **[CONVERSATION]**

### 19.8 Terraform/Terragrunt failures

| Failure | Likely investigation |
|---|---|
| `No value for required variable` | Child `inputs`, module variables, common HCL exposure |
| Branch mapping/key error | `BRANCH_NAME`, `GITHUB_REF_NAME`, `env_aliases`, env definitions |
| Failed module download | Git auth, module path, ref/tag, network proxy |
| State backend access denied | Correct Azure identity, RBAC, state account/network and container |
| Provider initialization failure | Provider version constraints, lockfile, registry/proxy |
| Plan includes surprising replacements | Compare Terraform state vs Azure API, module ref/version/input changes, drift history |
| Private Azure API unreachable | Runner location, VNet route, private endpoint DNS and firewall |

**EXAMPLE:** A `terragrunt run plan` that reports `Plan: 0 to add, 1 to change, 0 to destroy` is not necessarily safe to apply without reviewing *which* attribute changes; similarly a state/backend error doesn't mean the Azure resource was deleted.

### 19.9 UIER operational pattern

For every meaningful operational task:

- **Understanding:** What layer owns the affected resource and what is desired behavior?
- **Implementation:** Which module/repo/manifests/workflow should change and who authorizes it?
- **Execution:** Which reviewed commands/workflow runs/PRs actually occurred?
- **Results:** Evidence of desired resource/health/traffic, failures, rollback and unresolved risk.

## 20. Conflicting snapshots, caveats and corrections

This section is intentionally explicit. **Do not silently select the most convenient value as the truth.**

| Topic | Snapshot A | Snapshot B | How to resolve |
|---|---|---|---|
| AKS Kubernetes version | `1.34.4` in an IaC screenshot | `1.35.6` portal summary | Identify screenshot timestamps/module ref and query live AKS version/change history |
| `order-portal` node count | `node_count=1` in IaC source | Portal target 2 | Autoscaler may alter live node count; inspect min/max/desired and events |
| Workload Identity on platform AKS | Terraform AKS-002 excerpt: `workload_identity_enabled=false` | Later runner chat states WI available/enabled for a runner scenario | These could be **different clusters and dates**; inspect exact target AKS resource |
| Argo CD sync mode | Argo setup README says auto-sync disabled/manual or controlled sync | Merge/push GitHub workflow triggers Argo sync | Manual Argo sync requested by GitHub Actions can coexist with no auto-sync; inspect individual Application and CD workflow |
| Application GitOps repository name | `pss_cf_platform_mod_gitops` in platform README | `pss_cf_git_ops_deployment` in Argo README; `pss_cf_mod_gitops` in other contexts | Verify exact `repoURL` and `path` per ApplicationSet/target |
| Argo repo tree | One summary places definitions under `argocd/` | Later summary includes top-level `applicationsets/`, `bootstrap/`, `install/` | Use actual `git ls-tree -r` at pinned commit |
| Argo chart/manifests | Conversation notes upstream Argo v3.4.4 | No current pinned artifact verified in text export | Read install overlay source/ref and running image tags |
| Cert delivery | AKS CSI secret rotation interval 2m | Shared workflow creates ingress TLS Secret | Separate paths; trace specific consumer and workflow |
| Portal node pool setup | `AKS/` older reactpool | `AKS-002/` current order-portal | Keep instance/resource naming distinct |
| DAST environments | QA has populated configuration | Nonprod/prod placeholders in screenshot | Current branch/config at runtime may differ; check repo/variables before scanning |
| Security scanner semantics | Docker Bench described in an image list flow | Standard Docker Bench checks often concern host/runtime configuration | Validate reusable implementation, not generic scanner marketing name |
| Local lab cluster | Earlier generated order-processing-lab uses **Kind** | User later confirms **Minikube already installed** | Minikube is preferred for Phase 1, earlier starter is superseded for provisioning |
| LocalStack | Considered as AWS simulator | No explicit decision to install immediately | Keep as optional later exercise |
| GitHub OIDC and AKS WI | GitHub job-token subject mismatch | AKS SA token federation proposed | Separate identity flows and FIC trust issuers |
| ARC rollout mode | Early manual pilot, avoid Argo changes | Later shared Helm values/GitOps work | Treat as phases; verify actual current deployment owner |

The table is a **reconciliation backlog**, not a claim that resources are misconfigured. Some entries simply represent changed times, different repos, or different clusters.

## 21. Chronological project knowledge timeline

| Approximate date | Source-backed/conversation event | Status |
|---|---|---|
| 2026-09-10 | Induction/new enterprise project delivery; order-portal portal and potential self-service functionality discussed | CONVERSATION |
| 2026-09-13 | Personal system knowledge and first-90-days documentation plan | CONVERSATION |
| 2026-09-15 | First substantial order-portal KT: eight app repos, Kustomize, ACR, GitHub build/promote, Argo and Keycloak | DOCUMENTED in S1/S2 |
| 2026-09-15–17 | SSL certificate task, DNS/hostname, ingress, Key Vault connection, Kubernetes resource map and AKS node-pool walkthrough | DOCUMENTED in S2/S4/S8/S9 |
| 2026-09-16–17 | Terragrunt/Terraform repo and HCL inheritance mapped; `AKS-002` and other resource families examined | DOCUMENTED in S3/S5 |
| 2026-09-17–20 | Argo control-plane repository, Hub/Spoke registration/installer, root app, AppProject and ApplicationSet learning | DOCUMENTED in S6; later chat details |
| 2026-09-18–22 | ARC runners, OIDC subject mismatch, WI design, runner tiers and proposed team namespace isolation | CONVERSATION |
| 2026-09-22–23 | ARC Helm values, controller watch namespace, golden runner image/factory, hardening/security-agent requirements | CONVERSATION |
| 2026-09-23–29 | ARC runner manifest/image/SA investigation and GitOps integration details | CONVERSATION |
| 2026-10-06 | Runner entrypoint `umask 027`, `ulimit -c 0` design | CONVERSATION |
| 2026-10-07 | Dedicated ARC POC Azure/AKS details and incomplete local tool verification | CONVERSATION |
| 2026-10-10 | Local DevOps learning lab discussion: Terragrunt first, existing Minikube, Codex, optional LocalStack/Argo/Istio later | CONVERSATION |
| 2026-10-10 | Consolidated Markdown knowledge-base document authored from available sources | EXECUTED in this session |

**Chronology note:** User-provided filenames sometimes contain dates and relative labels such as “Yesterday”; those are not reliable absolute creation timestamps. Timeline above is approximate where indicated.

## 22. Highest-priority unresolved project questions

### 22.1 Architecture and source-of-truth questions

- Which **actual Git repo/branch/tag** currently owns each app, platform manifest, Argo installation, runner chart and reusable workflow?
- What is the **complete live hub/spoke inventory**, including `in-cluster` vs remote destinations?
- Is `AKS-002` definitely the currently active nonprod target for all platform apps, or are components still deployed on older `AKS/`?
- Which source commit/release produced the live node-pool counts and Kubernetes version?
- Do environment aliases (`qa`, `stage`, `staging`, `prod`) resolve valid values in current `env.hcl`?

### 22.2 Networking, security and secrets questions

- Which identities authenticate ACR image pulls, Key Vault mounts and certificate synchronization? Exact least-privilege scopes?
- Which networking resource provides the Storage account's private connectivity when its active private-endpoint map is empty?
- Why does the PostgreSQL private DNS zone RG contain an East US-oriented name in source?
- Which namespace has Istio sidecar injection or ambient enrollment, if any, and what mTLS policies are enforced?
- What are the exact certificate object name, issuer, renewal owner, expiry, SAN list, rotation workflow and rollback procedure?
- What is the effective NetworkPolicy enforcement in `frontend`, `keycloak`, runner and ingress namespaces?

### 22.3 GitOps and pipeline questions

- Are individual Argo Applications auto-synced, manually synced or explicitly synced by GitHub workflows? Which differs by environment?
- What does the reusable CD workflow do when a change has multiple workloads, partial health failure, rollback failure or stale last-good SHA?
- What does CODEOWNERS require and which GitHub Environment approvers govern prod?
- Which DAST stages are enabled in nonprod/prod today, what are exit-code/reporting rules, and have feature-branch reusable workflows been promoted?
- Which source repo is authoritative for application image tag bumps, and which PR checks are mandatory?

### 22.4 ARC runner workstream questions

- What is actually deployed on the runner POC cluster versus still proposed: namespaces, controller watch scope, runner tiers, service accounts, UAMIs/FICs and Azure RBAC?
- Is the runner identity intended to use GitHub OIDC federation, AKS WI or a hybrid for different job categories?
- Does `deny-imds` actually block IMDS and preserve required endpoint access?
- Where is the golden-image factory source, and which agents/hardening requirements have been tested inside the final image?
- Which runner scale-set Helm/chart versions are running, and was the entrypoint wrapper validated inside an ephemeral job?

### 22.5 Local lab questions

- Confirm Minikube runtime and kubeconfig context once the laptop is available.
- Confirm Windows/WSL distribution, Docker driver, available cores, actual RAM headroom, storage and developer CLI installation.
- Set up a **personal lab repository** and a Codex-accessible working environment without exposing company content.
- Decide Terraform/OpenTofu and Terragrunt version pair for repeatable learning; test locally before locking providers.
- Keep LocalStack deferred until the namespace/Terragrunt and Argo GitOps fundamentals work.

## 23. Progressive task log: what has and has not happened

### Understanding

- **Established:** Main platform layers and repository roles; app service catalog; AKS-002 and older AKS distinction; Kustomize; GitHub CI/CD gates; Argo Hub/Spoke mechanics; Istio shared ingress; Key Vault/CSI vs certificate workflow distinction.
- **Established from conversations:** ARC runner architecture and migration design, golden image/security wrapper goals, local learning lab constraints/sequence.
- **Unverified:** Current live state, all source URLs and credentials, the final deployed identity approach, successful lab commands on the laptop.

### Implementation

- **Performed in this documentation session:** Inspected ten mounted project `.txt` sources; searched accessible project file index; reviewed relevant prior conversation context; inspected generated order-processing-lab starter tree/README; authored this consolidated Markdown file.
- **Earlier assistant artifact:** Separate **Kind-based** educational order-processing-lab ZIP and README were generated previously; its cluster has not been deployed by this assistant on the user's machine.
- **Planned local implementation:** Minikube namespace via Terraform, then Terragrunt wrapper, then app/Argo/Kustomize, then Istio, later optional LocalStack/hub-spoke.

### Execution

- No Azure `apply`, Terraform `apply`, `kubectl apply`, Helm installation, AWS/LocalStack provisioning, Codex repository change, or GitHub workflow run on the user's behalf was performed by creating this document.
- Screenshots/transcribed records discuss enterprise executions and verification in KT, but absent primary run logs/IDs they are documented history, not fresh validation.
- The output of sample commands in this file is explicitly labeled **EXAMPLE**.

### Results

- One consolidated Markdown project knowledge base created at the output path indicated in the conversation.
- Knowledge gaps and contradictory source snapshots explicitly indexed.
- Private/company material organized for study, but **requires source review before any operational change**.

### Next Task

**Preferred immediate next slice:** Use Codex to draft a small personal-learning Terraform Kubernetes Namespace module and a Terragrunt configuration targeting the **existing Minikube** cluster, with a learning README, tests and `plan`/`apply`/`destroy` instructions. Review before applying locally. After that, build a simple Service/Deployment, then Argo CD, then Istio. Do not bootstrap LocalStack or a second cluster at the outset.

## 24. Interview-to-operation concept glossary (project relevant)

| Term | Meaning in this project |
|---|---|
| **AKS** | Managed Kubernetes cluster on Azure; control plane managed by Azure, workers in node pools |
| **Node pool** | Group of AKS worker nodes with common scaling/VM/scheduling characteristics |
| **Pod** | Kubernetes scheduling unit hosting app container(s) and sometimes sidecars |
| **Deployment** | Controller that manages ReplicaSets and stateless replica rollouts |
| **StatefulSet** | Controller for stable identities/ordered stateful workloads, used here by Keycloak |
| **ClusterIP Service** | Internal stable IP/DNS mapping to selected Pod endpoints |
| **Headless Service** | Service without virtual ClusterIP; supports peer discovery/Pod DNS |
| **ServiceAccount** | Kubernetes workload identity; can be federated to Azure through AKS OIDC |
| **NetworkPolicy** | L3/L4 Pod network access rules when supported/enforced by cluster networking |
| **PDB** | Budget limiting certain voluntary Pod disruptions |
| **Key Vault** | Azure store for sensitive secrets/keys/certificates |
| **SecretProviderClass** | Configures Secrets Store CSI provider behavior/mounting |
| **Managed identity/UAMI** | Azure principal for workload identity and RBAC |
| **OIDC/FIC** | Token trust + Azure federated credential connecting issuer/subject/audience to cloud identity |
| **Terraform** | Declarative IaC engine with state, plan and provider-driven apply |
| **Terragrunt** | Wrapper/tool for Terraform module reuse, environment configuration and dependency orchestration |
| **Kustomize** | Compose Kubernetes base manifests with environment overlays |
| **GitOps** | Git holds desired application state; reconciler compares with live infrastructure |
| **Argo CD Application** | Desired source, target destination and sync/health management unit |
| **ApplicationSet** | Generates multiple Applications from templates/generators |
| **AppProject** | Argo CD policy boundary for repositories, destinations and resource kinds |
| **Istio Gateway** | Gateway listener/host/TLS specification bound to ingress gateway workload |
| **VirtualService** | Istio routing rules for hostname, path, traffic weights and rewrites |
| **mTLS** | Mutual TLS between communicating identities/workloads when mesh policies support it |
| **ACR** | Azure container image registry used by source builds and AKS |
| **Argo sync** | Reconcile rendered desired Git resource state into target Kubernetes API |
| **Drift** | Difference between declared state and real resources |
| **ARC** | Actions Runner Controller managing elastic Kubernetes GitHub runners |
| **DinD** | Docker-in-Docker used in some runner jobs for container builds |
| **RunnerScaleSet** | ARC scale-set configuration for matched GitHub runner job workloads |
| **LocalStack** | Local emulator of selected AWS-style service APIs, not Kubernetes itself |
| **Minikube** | Local Kubernetes cluster suitable for workstation education |
| **Kind** | Kubernetes IN Docker, an alternative cluster tool; older draft used it |
| **Durable Functions** | Azure Functions orchestration mechanism for stateful long-running workflows |

## 25. Evidence index and useful source pointers

The following pointers refer to **line numbers within the accessible text files**, where helpful. They are stable within this local source snapshot, not guaranteed to match future re-exports. Most are **earlier assistant explanations of screenshots/transcripts**, not raw Git code.

| Topic | Primary source file and approximate line range |
|---|---|
| First KT application and build/deployment handoff | `1ST-KT.txt`, roughly L15–L275 |
| Deep KT analysis and app source/deployment separation | `KT Chat conversation.txt`, roughly L386–L1364 |
| Keycloak StatefulSet, Service, health, secrets, Shell API | `KT Chat conversation.txt`, roughly L1910–L3230 |
| Older `AKS/` vs current `AKS-002/`, Databricks and PostgreSQL | `KT CHAT whole.txt`, roughly L1470–L2090 |
| AKS portal version, pools, autoscale, node sizing | `2nd KT video+ portal images.txt`, roughly L778–L1444 |
| Terragrunt AKS module inputs/node pools/network/security/mesh | `Terraform setup Terragrunt file.txt`, roughly L1–L685 |
| Storage and ACR-001 vs ACR-002 | `Terraform setup Terragrunt file.txt`, roughly L690–L1610 |
| `context.hcl`, `env.hcl`, `project.hcl`, `root.hcl` | `Terraform setup Terragrunt file.txt`, roughly L1680–L2190 |
| Argo installation/hub-and-spoke/bootstrap/AppSets | `Argocdsetup.txt`, roughly L1–L932 |
| Expanded Argo repository tree and educational walkthrough | `Argocdsetup.txt`, roughly L945–L1910 |
| PR/OPA/Kustomize/dry-run | `Githubworkflow setup in modgitops.txt`, roughly L1126–L1450 |
| Argo promotion/health/rollback | `Githubworkflow setup in modgitops.txt`, roughly L1451–L1935 |
| DAST/read-config/reusable workflows and caveats | `Githubworkflow setup in modgitops.txt`, roughly L1936–L2390 |
| Istio Gateway, TLS config and every URL route | `Cluster aks-platform-nonprod-westus.txt`, roughly L7–L568 |
| Internal DNS, Key Vault workflow and TLS Secret | `Readme.txt`, roughly L5–L616 |
| High-level current platform knowledge graph | `Current system knowledge graph(16-9-26).txt`, L1–L71 |
| ARC runner design, identities and golden-image hardening | Relevant Sep–Oct prior KE project conversations, recovered as **conversation context**; no archived ARC source file directly attached in this compilation |
| Local lab planning and Minikube/Codex decision | Current conversation on 2026-10-10; order-processing-lab starter on filesystem inspected in this session |

### 25.1 What to capture next as authoritative primary evidence

1. Git commit hashes and definitive trees for IaC module repo, live IaC repo, Argo repo and both relevant GitOps repos.
2. `terraform plan`/Terragrunt configuration values from approved CI (without credentials or secret values).
3. Azure resource JSON reports for AKS/node pools/network/identity, with sensitive identifiers redacted where appropriate.
4. Argo CD Application/ApplicationSet `spec.source`, `spec.destination`, project and sync-policy excerpts.
5. GitHub Actions workflow run links/IDs and referenced reusable-workflow commit SHA.
6. Actual `SecretProviderClass` and TLS sync workflow behavior without private keys or certificate PFX contents.
7. ARC Helm release actual values, target namespace/ServiceAccount/FIC role mapping and controlled POC test outputs.
8. Local lab tool versions and Minikube status when laptop available.

## 26. Closing mental map

```text
                         PLATFORM ENGINEERING
                                  |
             +--------------------+--------------------+
             |                    |                    |
       INFRASTRUCTURE          GITOPS / CD          RUNTIME / TRAFFIC
             |                    |                    |
     Terragrunt/Terraform       GitHub Actions        AKS/Kubernetes
             |                    |                    |
     Module repo + state     PR / policy gates     Deployments / Services
             |                    |                    |
         Azure AKS             Argo CD              Keycloak / apps
         ACR / KV              sync / health          PostgreSQL / KV
         MI / DB                   |                    |
         Databricks                +---- Istio routes ---+
             |                                      |
         Private network                     Internal HTTPS endpoint

     SEPARATE BUT RELATED:  ARC ephemeral GitHub runners, Workload Identity,
     hardened runner golden-image factory and team namespace boundaries.

     LEARNING LAB: Minikube first → Terraform resource → Terragrunt wrapper
     → Kubernetes apps → Argo CD → Kustomize → Istio → optional LocalStack
     → eventual hub/spoke simulation, assisted by Codex.
```

**The durable lesson:** Infrastructure, application desired state, identity, security, and request routing are separate control planes with explicit handoffs. When something breaks, identify the **owning control plane** first. When something changes, preserve **source-of-truth and validation evidence** instead of relying on a diagram alone.

---

### Change log

| Date | Change | Evidence level |
|---|---|---|
| 2026-10-10 | Initial full consolidated knowledge base authored from accessible project sources and prior relevant chat context | File authored locally; technical facts remain subject to source verification |

**Future update rule:** Preserve the existing history, append corrections rather than overwriting contradictory evidence, distinguish planned from executed work, and update `Next Task` when a new concrete decision is made.
