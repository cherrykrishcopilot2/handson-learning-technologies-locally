# Application Architecture Teacher: placement and connections

Date: 2026-10-11, Asia/Calcutta.
Decision: selected by the user. Most application and platform components are future work.
Record: [Task 013](../tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md).

## 1. Where to start

Read Sections 2 and 3 first. Identify each component's location and purpose.
Then follow one order through Section 4.
Read Section 5 to understand how code becomes a deployed application.
Use Section 6 to explain the network boundary before adding storage calls.
Finish with the learning route and understanding questions.

These explanations use short sentences and consistent terms based on ASD-STE100.
They do not claim certified conformance to the complete standard.

## 2. The selected architecture and its reason

Run the frontend, API and worker in Minikube.
Run Argo CD and the Istio components in the cluster when their lessons begin.
Keep LocalStack in its Docker container outside Minikube.
The application calls the emulator through an explicitly configured network endpoint.

An API is an interface that accepts requests and returns responses.
An endpoint is the address that a client uses to reach that interface.
S3 stores objects, such as receipt files.
DynamoDB stores records, such as order IDs and status.
SQS holds messages that a worker can receive and process.

In an AWS deployment, these three services run separately from the application's Kubernetes Pods.
This lab keeps that service boundary visible.
LocalStack emulates their APIs. It does not reproduce AWS availability, durability, identity or network isolation.

EKS is different. Amazon EKS provides managed Kubernetes.
Minikube supplies our local Kubernetes learning cluster. It is not a full EKS emulator.
We are not provisioning an EKS cluster or real AWS resources in this lab.
See the [AWS EKS overview](https://docs.aws.amazon.com/eks/latest/APIReference/Welcome.html).

## 3. Technology and placement table

"Recorded" means earlier task evidence exists. It is not a fresh runtime health check.
"Planned" means the component or integration has not been completed.

| Technology or component | Placement | Purpose and connection | Status |
| --- | --- | --- | --- |
| Windows and PowerShell | Laptop | Run tools and the learning scripts. | Recorded |
| WSL2 and Docker Desktop | Laptop platform | Provide the Linux container engine. | Recorded |
| Docker Compose | File and tool on laptop | Start the separate LocalStack container from compose.yaml. | Verified in Task 012 |
| Minikube | Docker-hosted cluster on laptop | Provide Kubernetes nodes and a control plane. | Runtime recorded; learner checkpoint pending |
| Kubernetes | Inside Minikube | Run and expose application workloads. | Foundation exercise recorded |
| HTML/JavaScript frontend and web server | Server Pod inside cluster; downloaded code runs in browser | Serve the order form. Browser code calls the API. | Source and host preview verified in Task 014; Pod deployment planned |
| Python API and AWS SDK | API Pod inside cluster | Validate orders; later call DynamoDB and SQS APIs. | Memory-only Python source verified in Task 014; AWS SDK and Pod deployment planned |
| Python worker and AWS SDK | Worker Pod inside cluster | Receive SQS messages; update DynamoDB; save receipts in S3. | Planned |
| Deployments, Services, DNS and configuration objects | Kubernetes cluster | Keep Pods running, address them and supply configuration. | Application resources planned |
| LocalStack | Docker container outside Minikube | Supply local S3, DynamoDB and SQS APIs. | Activated and tested in Task 012 |
| S3 and DynamoDB | Within external LocalStack container | Store receipt objects and order records. | Smoke checks passed; app integration planned |
| SQS | Within external LocalStack container | Hold background processing messages. | Available; queue exercise pending |
| Terraform | Tool on laptop; state outside Git | Create the emulator's bucket, table and queue. | Kubernetes sandbox verified; AWS resources planned |
| Terragrunt | Tool/configuration on laptop | Supply inputs and dependencies to Terraform units. | Learning and application use planned |
| kubectl and Minikube CLI | Tools on laptop | Inspect objects, deploy manually at first, and manage the local cluster. | Recorded |
| Helm and Kustomize | Tools on laptop; rendering also within Argo CD later | Turn charts/values or bases/overlays into Kubernetes objects. | Application lessons planned |
| Git and GitHub | Local clone and private remote repository | Store code, infrastructure configuration and deployment definitions. | In use |
| Argo CD | Controller Pods inside cluster | Read Git, render the selected source, and reconcile Kubernetes objects. | Planned |
| Istio | Control plane, gateway and participating workload proxies inside cluster | Apply ingress, service routing and later mesh security policy. | Planned |
| lstk CLI and activation credential | CLI and protected credential on laptop | Inspect the external emulator; activate it through local setup. | Verified in Task 012 |
| GitHub Actions and image registry | Separate future delivery services | Build/publish images and update Git references when CI is introduced. | Optional; not configured |
| Keycloak and PostgreSQL/PVC | Separate future extension workloads inside cluster | Teach login and identity storage. Do not replace the order store without a separate decision. | Extension only |
| TLS, RBAC and NetworkPolicy | Gateway, Kubernetes API permissions and workload network policy | Teach secure access and permitted communication. | Later exercises |
| Metrics and dashboards | Future cluster extension; tool selection pending | Observe application and platform behavior. | Optional; not installed |

PVC means PersistentVolumeClaim. It requests storage for a Kubernetes workload.
TLS protects a network connection. RBAC controls permitted Kubernetes API operations.
A NetworkPolicy declares permitted Pod network traffic when the cluster network implementation enforces it.
The optional rows are learning extensions. They are not prerequisites for the first order.

## 4. Follow one order: target request path

This is the selected future layout. It is not proof that the application is deployed.
Boxes show where programs run. Solid arrows show runtime requests or responses.

```mermaid
flowchart TB
  BROWSER["Laptop browser: HTML and JavaScript"]
  subgraph ENGINE["Laptop: Docker Desktop with WSL2"]
    subgraph CLUSTER["Minikube: Kubernetes cluster"]
      GATE["Istio ingress gateway: later HTTP routing"]
      WEB["Frontend Deployment and Service: serve web files"]
      API["Python API Deployment and Service: AWS SDK"]
      WORK["Python worker Deployment: AWS SDK"]
      PROXY["Istio control plane and workload proxies: later mesh policy"]
      GATE -->|"request web files"| WEB
      GATE -->|"submit order or read status"| API
      PROXY -.->|"configure participating proxies"| API
      PROXY -.->|"configure participating proxies"| WORK
    end
    subgraph EXTERNAL["Outside Minikube: LocalStack Docker container"]
      DDB["DynamoDB API: order records"]
      SQS["SQS API: processing messages"]
      S3["S3 API: receipt objects"]
    end
    API -->|"network endpoint pending verification: write or read order"| DDB
    API -->|"send processing message"| SQS
    WORK -->|"receive and delete completed message"| SQS
    WORK -->|"update order status"| DDB
    WORK -->|"write receipt"| S3
  end
  BROWSER -->|"HTTP now; HTTPS in later lesson"| GATE
  WEB -->|"return web files to browser"| BROWSER
```

The web server returns files. The browser executes the JavaScript in those files.
The browser sends API requests through ingress. The frontend server need not call AWS services.
Initially, port-forwarding provides access. Istio replaces that access route during its lesson.
All arrows crossing into LocalStack require a reachable endpoint; none have been verified from an application Pod yet.

1. The browser submits an item and quantity.
2. The API validates the input and creates an order ID.
3. The API stores the order in DynamoDB and sends a message to SQS.
4. The worker receives the message and performs the order-processing exercise.
5. The worker stores a receipt in S3 and updates the order status.
6. The worker deletes the message after successful processing.
7. The browser asks the API for status and displays the answer.

Writing the record and sending the message are separate operations.
Later lessons must handle failed sends, retries and duplicate messages.
An order ID helps prevent duplicate processing from producing incorrect results.

## 5. Follow a change: target delivery and management path

Dotted arrows below show management actions, not customer requests.
We introduce each tool separately before combining them.

```mermaid
flowchart TB
  GIT["GitHub: code, Dockerfiles, HCL, Helm, Kustomize and YAML"]
  CI["Optional GitHub Actions: future image builds"]
  REG["Optional registry: future image distribution"]
  subgraph HOST["Laptop tools: outside Minikube"]
    PS["PowerShell: run learning commands"]
    BUILD["Docker: build application images"]
    LOAD["Minikube CLI: load local images"]
    COMPOSE["Docker Compose: LocalStack container lifecycle"]
    LSTK["lstk CLI: inspect external LocalStack endpoint"]
    TG["Terragrunt: inputs and unit dependencies"]
    TF["Terraform: infrastructure plan, apply and state"]
    RENDER["Helm or Kustomize: local render and learning"]
    KUBECTL["kubectl: first manual deployment and inspection"]
  end
  subgraph CLUSTER["Minikube: Kubernetes API and controller Pods"]
    KAPI["Kubernetes API: declared objects"]
    ARGO["Argo CD: GitOps controller"]
    ARRENDER["Argo CD repo server: Helm or Kustomize rendering"]
    APP["Frontend, API, worker and their Services"]
    MESH["Istio: gateway, proxies and traffic configuration"]
    EXT["Optional later: Keycloak, PostgreSQL/PVC and observability"]
    SECURITY["Later TLS, RBAC and NetworkPolicy exercises"]
    ARGO -.->|"request desired manifests"| ARRENDER
    ARRENDER -.->|"return rendered objects"| ARGO
    ARGO -.->|"sync app and declared routing objects"| KAPI
    KAPI -.->|"controllers reconcile"| APP
    KAPI -.->|"declared configuration"| MESH
    KAPI -.->|"separate extension lessons"| EXT
    KAPI -.->|"permissions and policy objects"| SECURITY
  end
  LS["Outside cluster: LocalStack and its S3, SQS, DynamoDB APIs"]
  GIT -.->|"local clone"| PS
  PS -.-> BUILD
  BUILD -.->|"built images"| LOAD
  LOAD -.->|"local image availability"| APP
  PS -.-> COMPOSE
  COMPOSE -.->|"start or stop emulator container"| LS
  PS -.-> LSTK
  LSTK -.->|"inspect existing endpoint"| LS
  PS -.-> TG
  TG -.->|"invoke with selected inputs"| TF
  TF -.->|"create table, queue and bucket"| LS
  PS -.-> RENDER
  RENDER -.->|"rendered objects"| KUBECTL
  KUBECTL -.->|"manual apply before GitOps; inspection later"| KAPI
  GIT -.->|"Argo CD reads selected revision"| ARRENDER
  GIT -.->|"future build trigger"| CI
  CI -.->|"publish images"| REG
  REG -.->|"future node image pulls"| APP
```

GitOps means using Git configuration to define and reconcile the desired deployed state.
Argo CD manages Kubernetes objects. It does not manage this Compose container or build application images.
Helm and Kustomize produce configuration. They are not customer request processing services.
Do not make Helm and Kustomize separate active owners of the same release.
Terraform creates the table, bucket and queue. The API and worker write their contents.
Keep Terraform state local and outside Git. Recreate resources against each laptop's emulator.
The first Terraform Kubernetes namespace remains a separate sandbox.
Do not let Terraform and Argo CD manage the same application object.
Platform installation ownership must be recorded before Argo CD adopts platform components.
Hosted CI does not automatically reach laptop Minikube. The registry path is a future delivery exercise.
See the [Argo CD overview](https://argo-cd.readthedocs.io/en/stable/).

## 6. Understand the network boundary

The verified endpoint is http://127.0.0.1:4566 from the Windows host.
A Pod's loopback address identifies that Pod's network space.
It does not identify the Windows host or the separate LocalStack container.
The current host binding is loopback only. Do not assume host.minikube.internal can reach it.
Minikube's [host access guide](https://minikube.sigs.k8s.io/docs/handbook/host-access/) explains this restriction.

Before storage integration, select a private route between the Minikube node and LocalStack.
Possible approaches include a shared Docker network or a deliberately configured host interface.
Choose the route during the networking exercise, then test it from a disposable Pod.
Supply the verified service endpoint through application configuration.
Do not copy a container IP into every source file.
This documentation task does not change networks, port bindings or credentials.

## 7. Our next learning route

1. Finish the open Terraform configuration, live-object and state explanation.
2. Build the smallest order form and API. Begin with temporary in-memory storage.
3. Run that application in Docker, then deploy it in Minikube.
4. Verify Pod-to-LocalStack connectivity before adding DynamoDB and S3 calls.
5. Learn Terraform and Terragrunt resource provisioning against the emulator.
6. Add SQS and the worker. Practise retries and duplicate handling.
7. Introduce Kustomize and Helm configuration lessons.
8. Transfer app deployment management to Argo CD.
9. Add Istio routing and mesh exercises. Add extensions in separate lessons.

Current numbered stage checklists remain in place. This decision does not complete or renumber them.
Each lesson includes explanation, prediction, practice, observation, failure recovery and learner explanation.

## 8. Recorded state and questions

Task 012 records activated LocalStack, CLI installation and passing S3/DynamoDB smoke checks.
SQS is available but its processing exercise has not run.
Task 014 adds frontend and memory-only Python API source with a verified laptop preview.
Read [Application Teacher](<../apps/order-processing/Application Teacher.md>) for the current request path.
Application containers, Kubernetes manifests, Argo CD, Istio and Pod-to-LocalStack integration remain planned.
The user requested doing Docker and Kubernetes implementation together in a later hands-on session.
No runtime operation was performed for this architecture decision.

- Where does the frontend JavaScript execute after the web server returns it?
- Why does Pod localhost not reach LocalStack?
- Which tool creates a DynamoDB table? Which program writes an order record?
- Does Argo CD receive customer orders or reconcile deployment configuration?
- Is EKS an external database service, or a managed Kubernetes platform?

Explain the answers before continuing to the next lesson.
