Readme 

Yes, Cherry. This README is the missing piece. It documents the **intended cluster deployment, ingress, TLS certificate, Key Vault sync, and DNS model**. Now we can stop inferring several things because the README states them directly.

## 1. Repository purpose and layout

The README describes `pss_cf_platform_mod_gitops` as the GitOps manifest repository for platform AKS clusters, including **Keycloak, the unified portal, and other shared platform services**.

The important structure shown is:

```text
pss_cf_platform_mod_gitops/
│
├── base/
│   └── keycloak/
│       # environment-agnostic manifests
│       # Service, StatefulSet, PDB, etc.
│
├── environments/
│   └── nonprod/
│       ├── namespace-keycloak.yaml
│       ├── namespace-platform-ingress.yaml
│       ├── kustomization.yaml
│       └── keycloak/
│           # non-prod Keycloak configuration
│           # Key Vault secrets + DB/hostname config
│
└── clusters/
    └── aks-platform-nonprod-westus-002/
        ├── kustomization.yaml
        └── nonprod-ingress/
            ├── platform-ingress-gateway.yaml
            └── platform-ingress-vs.yaml
```

The README explicitly identifies:

```text
clusters/aks-platform-nonprod-westus-002
```

as the **deploy entry point / Argo CD Application path**.

That gives us this deployment relationship:

```text
Argo CD
   ↓
clusters/aks-platform-nonprod-westus-002
   ↓
Kustomize
   ├── environments/nonprod
   └── nonprod-ingress
          ↓
        AKS
```

---

# 2. Ingress model

This part is particularly useful.

The README says **all applications use one shared internal Istio ingress gateway**:

```text
aks-istio-ingressgateway-internal
```

with internal load-balancer IP:

```text
10.47.180.223
```

And specifically:

> No per-app load balancers.

So this is **not**:

```text
Shell       → Load Balancer 1
Keycloak    → Load Balancer 2
Admin       → Load Balancer 3
Dashboard   → Load Balancer 4
```

Instead:

```text
                  Internal network
                         │
                         ▼
                    10.47.180.223
                         │
                         ▼
            Shared Istio Ingress Gateway
                         │
                         ▼
                Aggregate VirtualService
                         │
           ┌─────────────┼─────────────┐
           ▼             ▼             ▼
        Keycloak       Argo CD      FusionHub
```

That is considerably cleaner.

---

# 3. One hostname

The shared hostname is:

```text
dev.ipsfusionhub.honeywell.com
```

The applications are differentiated by **URL paths**, not separate hostnames.

For example, the README explicitly shows:

```text
/argocd
   ↓
argocd-server.argocd.svc:80

/keycloak
   ↓
keycloak.keycloak.svc:80
```

And from the VirtualService screenshots we already saw the additional application paths.

Therefore:

```text
dev.ipsfusionhub.honeywell.com
│
├── /argocd
├── /keycloak
├── /shell
├── /shell-api
├── /admin
├── /admin-api
├── /agent
├── /agent-api
├── /dashboard
└── /dashboard-api
```

One host, many paths.

---

# 4. TLS termination is explicitly documented

The README says:

> The gateway terminates TLS (`mode: SIMPLE`) and forwards plain HTTP to the backends.

That's important.

```text
Client
  │
  │ HTTPS
  │ TLS encrypted
  ▼
Istio Gateway
  │
  │ TLS TERMINATION
  ▼
HTTP
  │
  ├── Keycloak :80
  ├── Argo CD :80
  ├── Shell :80
  ├── Admin :80
  └── etc.
```

So the certificate protects:

```text
Client
   ↕
Istio Gateway
```

It isn't necessarily used for the Gateway-to-backend leg shown here.

---

# 5. 🔐 The README confirms the certificate architecture

This is probably the most important paragraph for your certificate task.

The README states that the Gateway certificate is a:

```text
kubernetes.io/tls Secret
```

named:

```text
tls-dev-ipsfusionhub-honeywell-com
```

in namespace:

```text
aks-istio-ingress
```

And crucially:

> It is **not created by these manifests**.

That answers one of our earlier questions.

You won't find something like this in this GitOps repo:

```yaml
kind: Secret
metadata:
  name: tls-dev-ipsfusionhub-honeywell-com
```

because a separate workflow is responsible for it.

---

# 6. Where does the certificate come from?

The README tells us.

A shared workflow:

```text
Sync Key Vault Secrets To Kubernetes
```

from repository:

```text
pss_cf_shared_workflows
```

pulls the certificate from **Azure Key Vault** and creates/updates the Kubernetes Secret.

So now the certificate chain is confirmed:

```text
Azure Key Vault
kv-ips-dev-westus-001
        │
        │
        ▼
pss_cf_shared_workflows
        │
"Sync Key Vault Secrets To Kubernetes"
        │
        ▼
AKS
aks-platform-nonprod-westus-002
        │
        ▼
namespace:
aks-istio-ingress
        │
        ▼
kubernetes.io/tls Secret
tls-dev-ipsfusionhub-honeywell-com
        │
        ▼
Istio Gateway
credentialName:
tls-dev-ipsfusionhub-honeywell-com
```

🎯 **That is the end-to-end relationship you were trying to understand earlier between Key Vault certificates and Kubernetes Secrets.**

---

# 7. Workflow inputs

The README even documents what needs to be supplied to the shared workflow.

| Input                 | README value                         |
| --------------------- | ------------------------------------ |
| `action`              | `create`                             |
| `keyvault_name`       | `kv-ips-dev-westus-001`              |
| `certificate_name`    | Certificate object name in Key Vault |
| `secret_name`         | `tls-dev-ipsfusionhub-honeywell-com` |
| `namespace`           | `aks-istio-ingress`                  |
| `aks_resource_group`  | `rg-ips-platform-nonprod-westus-001` |
| `aks_cluster_name`    | `aks-platform-nonprod-westus-002`    |
| `aks_subscription_id` | documented in README                 |

There's one important gap:

```text
certificate_name
```

The README deliberately says essentially:

```text
(the cert object name in the Key Vault)
```

So the **actual Key Vault certificate object name isn't shown in this README screenshot**.

That is something you should identify before doing the certificate task.

---

# 8. DNS is now confirmed too

The README says to create/point an **internal A record**:

```text
dev.ipsfusionhub.honeywell.com
                │
                │ A record
                ▼
          10.47.180.223
```

And explicitly marks it:

```text
Internal Only
```

Remember that `10.x.x.x` is private address space anyway.

So the traffic path becomes:

```text
User
 │
 │ dev.ipsfusionhub.honeywell.com
 ▼
Internal DNS
 │
 │ A record
 ▼
10.47.180.223
 │
 ▼
Internal Load Balancer
 │
 ▼
AKS-managed Istio Ingress Gateway
 │
 │ HTTPS :443
 ▼
TLS termination
 │
 ▼
VirtualService
 │
 ├── /keycloak
 ├── /argocd
 ├── /shell
 ├── /admin
 ├── /agent
 └── /dashboard
```

Now DNS, SSL, ingress and application routing all fit together.

---

# 9. SAN requirement 🔐

There's another important warning in the README:

> The TLS certificate must have a SAN that matches the shared host `dev.ipsfusionhub.honeywell.com`.

This is critical.

The certificate needs to be valid for:

```text
dev.ipsfusionhub.honeywell.com
```

For example, when the browser connects:

```text
https://dev.ipsfusionhub.honeywell.com
```

it effectively asks:

```text
Server:
"Here's my certificate."

Client:
"Does this certificate cover
 dev.ipsfusionhub.honeywell.com?"
```

The certificate SAN needs to match the hostname.

Otherwise you can have a perfectly valid, non-expired certificate and still get a hostname/certificate validation error.

---

# 10. The README has a "CONFIRM BEFORE APPLYING" warning

This deserves attention.

The README says the hostname:

```text
dev.ipsfusionhub.honeywell.com
```

is **shared across services**.

If that hostname changes, multiple places must remain synchronized.

The README specifically calls out things such as:

```text
Gateway hosts
VirtualService hosts
Keycloak KC_HOSTNAME
DNS
TLS certificate SAN
```

Think of those as five gears that must mesh:

```text
                 Shared hostname
       dev.ipsfusionhub.honeywell.com
                       │
        ┌──────────────┼──────────────┐
        ▼              ▼              ▼
     Gateway      VirtualService     DNS
        │
        ├──────────────┬──────────────┐
        ▼              ▼              ▼
  TLS cert SAN    KC_HOSTNAME     A record
```

Changing only one is dangerous.

For example:

```text
DNS
dev.newdomain.com
```

while certificate SAN remains:

```text
dev.ipsfusionhub.honeywell.com
```

would create a TLS hostname mismatch.

---

# 11. Why Keycloak has those proxy settings

The README also answers another thing we previously inferred.

It says Keycloak runs with settings such as:

```text
KC_HTTP_ENABLED=true
KC_PROXY_HEADERS=xforwarded
KC_HOSTNAME=<hostname>
KC_HOSTNAME_STRICT=true
```

Why?

Because:

```text
Browser
   │
   │ HTTPS
   ▼
Istio
   │
   │ TLS terminated
   ▼
HTTP
   │
   ▼
Keycloak
```

Keycloak needs to understand that the original client request came through a reverse proxy and was externally HTTPS.

That's where forwarded headers become important.

---

# 🧠 Your SSL task mental model

This is the one I'd want you to memorize, Cherry:

```text
                 CERTIFICATE SIDE

             Azure Key Vault
          kv-ips-dev-westus-001
                   │
                   │ certificate
                   ▼
        Shared GitHub Workflow
    Sync Key Vault Secrets To Kubernetes
                   │
                   ▼
          Kubernetes Secret
 tls-dev-ipsfusionhub-honeywell-com
                   │
                   ▼
             Istio Gateway
                   │
                   │ TLS termination
                   ▼


                   TRAFFIC SIDE

 dev.ipsfusionhub.honeywell.com
                   │
                   ▼
             Internal DNS
                   │
                   ▼
             10.47.180.223
                   │
                   ▼
       Internal Istio Gateway
                   │
                   ▼
            VirtualService
                   │
       ┌───────────┼────────────┐
       ▼           ▼            ▼
    Keycloak     Argo CD     FusionHub
```

The certificate side and traffic side **meet at the Istio Gateway**.

That's the architectural center of your SSL task.

## What I would capture in your KT notes

At this point, you have enough evidence to write this as the environment's certificate runbook skeleton:

```text
Hostname
dev.ipsfusionhub.honeywell.com

DNS
Internal A record
→ 10.47.180.223

Key Vault
kv-ips-dev-westus-001

Key Vault certificate
→ exact object name still needs confirmation

AKS
aks-platform-nonprod-westus-002

Resource Group
rg-ips-platform-nonprod-westus-001

Ingress
AKS-managed internal Istio ingress

Kubernetes Namespace
aks-istio-ingress

TLS Secret
tls-dev-ipsfusionhub-honeywell-com

Secret Type
kubernetes.io/tls

Istio Gateway
platform-ingress-gateway

TLS Mode
SIMPLE

TLS Versions
1.2 → 1.3

Certificate Sync
pss_cf_shared_workflows
→ Sync Key Vault Secrets To Kubernetes

Backend traffic
Plain HTTP after TLS termination
```

The **next repo I would inspect is `pss_cf_shared_workflows`**, specifically **`Sync Key Vault Secrets To Kubernetes`**. That's the machinery that will tell us exactly how certificate rotation/update happens. Once we see that workflow, we can trace your actual renewal procedure from **new Key Vault certificate version → Kubernetes Secret update → Istio serving the renewed certificate**.

### UIER

**Understanding:** The README confirms that one internal Istio Gateway fronts the platform and terminates TLS.

**Implementation:** Key Vault stores the source certificate; a shared workflow creates/updates `tls-dev-ipsfusionhub-honeywell-com` in `aks-istio-ingress`; the Istio Gateway references that credential.

**Execution:** Internal DNS resolves `dev.ipsfusionhub.honeywell.com` to `10.47.180.223`, HTTPS reaches Istio, TLS terminates, and the VirtualService performs path-based routing.

**Results:** We now have almost the entire SSL architecture. The remaining operational detail is the **exact Key Vault certificate object and the implementation of the shared sync workflow**.
