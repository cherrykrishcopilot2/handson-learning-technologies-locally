# Order Processing Lab: learn through one application

Date: 2026-10-11, Asia/Calcutta.
Status: application placement selected on 2026-10-11. LocalStack remains outside Minikube; application workloads run inside. Current stage checklists remain active.

## Recommendation and reason

Use one small application throughout the course. Add one capability at a time.
Use Order Processing Lab as the project name. Example lab identifiers use order-processing-lab.
The application gives each technology a clear purpose and a visible result.
Keep short foundation exercises when they make a concept easier to understand.
The completed Terraform namespace exercise remains useful evidence.
Stage 0 and Stage 1 learner checkpoints remain open.

The current plan already introduces a frontend and backend.
The main change would make the order portal the course project and bring AWS emulation into the main learning path.
The supplied ZIP has a hello service and static frontend. It is a starting point, not a complete order portal.

## Where to start next

### Current Terraform and Terragrunt focus, 2026-10-12

The user clarified that Terraform should provision local AWS resources, then connect the same work to Terragrunt.
The namespace exercise is an introduction using the Kubernetes provider. It does not replace AWS provisioning.
The next slice uses the AWS provider against external LocalStack: S3 bucket, DynamoDB table, then SQS queue.
Use explicit local endpoints and dummy AWS credentials; do not target a real AWS account.
Existing storage smoke-test fixtures were created by scripts, not by Terraform state.
After Terraform provisions all three resource types, wrap the same reusable module with Terragrunt.
Explain root/common/environment configuration, inherited inputs, outputs, and dependencies using these concrete resources.
Keep the existing Terraform state available outside disposable Terragrunt cache directories.
Verify the first Terragrunt plan has no unintended resource changes; do not recreate resources just to change the wrapper.
The AWS module, state transition, and Terragrunt wrapper are planned, not implemented.
Application workloads retain their selected placement inside Minikube; LocalStack stays outside in Docker.
Teach continuously, then supply actual pushed topic commits for separate ChatGPT assessment.

### Earlier starting route, 2026-10-11

The route below is historical. The current AWS-first slice above guides the next lesson.

Start with one short foundation session, using [Terraform Teacher.md](<../labs/stage-01-terraform/Terraform Teacher.md>).
Read Sections 1–4. Explain the desired configuration, live object, and recorded state.
Then use Section 5 to connect each HCL file to its purpose.
Before practising, check the explicit local context and current cluster readiness using Section 6.
Follow Section 7 one operation at a time: create, inspect, change a label, repair, and destroy the empty sandbox namespace.
Explain each plan before apply. Confirm the observed result after apply.
The earlier agent run is evidence of execution, not proof of learner understanding.
Refresh readable copies after saved plans or state change.

Task 014 prepares the simple order form and API source with a laptop-only Python preview.
Dockerfiles, image builds and Kubernetes manifests wait for the learner's hands-on session.
The form sends an item and quantity. The API returns an order ID and allows a status query.
Use in-memory storage initially and explain what happens when the API restarts.
Then deploy that same application to the existing Minikube cluster.
Add LocalStack storage, Terraform/Terragrunt provisioning, and a worker in subsequent milestones.
Later stages introduce repeatable configuration, GitOps, mesh traffic, and operations.
This starting route is guidance. No new application code or resource operation was performed for this follow-up.

## Selected placement and teaching guide

Read [Application Architecture Teacher](<Application Architecture Teacher.md>) for the full technology table and request/deployment diagrams. [Task 013](../tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md) records the decision. Pod-to-LocalStack connectivity is still pending verification; the current host loopback endpoint is not an application Pod endpoint.

## Target architecture

This chart shows the selected placement after the later milestones are complete.
It does not show the current deployed state.
LocalStack remains a Docker container outside Minikube in the selected architecture.
The current shell is PowerShell. Docker Desktop uses its WSL2 backend.

```mermaid
flowchart TB
  %% Git supplies the declared application configuration.
  GIT["Git repository: application manifests"]
  USER["Browser: submit an order and read its status"]

  subgraph HOST["Local Windows computer: PowerShell and Docker Desktop"]
    direction TB
    TG["Terragrunt: module inputs and dependencies"]
    TF["Terraform: create local AWS resources"]
    TG --> TF

    subgraph CLUSTER["Existing Minikube cluster: later target"]
      direction TB
      ARGO["Argo CD: reconcile application manifests"]
      MESH["Istio: ingress and traffic policy"]
      FRONT["Frontend Pod: serve the web interface"]
      API["API Pod: validate and accept orders"]
      WORKER["Worker Pod: process queued orders"]
      MESH -->|"web requests"| FRONT
      MESH -->|"API requests"| API
      %% Deployment arrows are separate from application requests.
      ARGO -.-> FRONT
      ARGO -.-> API
      ARGO -.-> WORKER
    end

    subgraph EMULATOR["LocalStack Docker container: emulated AWS services"]
      direction LR
      DB["DynamoDB: order records"]
      QUEUE["SQS: processing messages"]
      FILES["S3: receipt files"]
    end

    API -->|"store and read orders"| DB
    API -->|"enqueue order ID"| QUEUE
    WORKER -->|"receive and acknowledge messages"| QUEUE
    WORKER -->|"update order status"| DB
    WORKER -->|"save receipt"| FILES
    %% Terraform creates the infrastructure used by the application.
    TF -.-> DB
    TF -.-> QUEUE
    TF -.-> FILES
  end

  GIT -.-> ARGO
  USER -->|"HTTP requests"| MESH
  classDef app fill:#dcfce7,stroke:#16a34a,color:#14532d;
  classDef platform fill:#ede9fe,stroke:#7c3aed,color:#3b0764;
  classDef aws fill:#fef3c7,stroke:#d97706,color:#78350f;
  class FRONT,API,WORKER app;
  class ARGO,MESH,TG,TF platform;
  class DB,QUEUE,FILES aws;
```

Solid arrows show application requests or tool input.
Dotted arrows show resource management or Git reconciliation.
The browser runs the frontend code and sends API requests through the ingress.
Argo CD controls deployment. Istio controls application traffic.
Terraform creates the table, queue, and bucket. The API and worker write their contents.
Image building and loading are separate Docker steps covered in the application milestones.
The first Docker and Kubernetes lessons use direct ports or port-forwarding before Istio is installed.

## Application scope

Use a simple HTML/JavaScript frontend, a Python API, and a Python worker added later.
Start with one form: item, quantity, submit, and order status.
Use temporary in-memory storage for the first request exercise. Explain that a process restart loses that data.
Then add DynamoDB through LocalStack for order records.
Add S3 for receipt files. Add SQS when background processing becomes the lesson.
Keep payments, complex user management, and a second database outside the first application slice.
Keycloak, PostgreSQL, and extended monitoring can remain later exercises.

### Final application flow, target

1. The browser sends an order to the API.
2. The API validates the request and stores an order record.
3. The API submits a processing message to SQS.
4. The worker receives the message and processes the order.
5. The worker writes a receipt to S3 and updates the order status in DynamoDB.
6. The browser requests the status and displays the result.

Explain the boundary between writing a record and sending a message.
These operations do not form one automatic transaction.
Later failure lessons must cover message retry, duplicate handling, and failed message submission.
Use an order ID to make repeated processing safe. Do not claim exactly-once processing.

## Proposed sequence

These are proposed milestones. They do not renumber the current stage files yet.

| Milestone | Application result | Technology and checkpoint |
| --- | --- | --- |
| Foundation | Explain the existing local cluster and Terraform exercise | Finish the open Stage 0/1 learner checks. Explain configuration, live resources, state, plan, and apply. |
| 1. First request | A form submits an order and shows an API response | Docker images, containers, ports, logs, and process lifetime. Predict what survives a restart. |
| 2. Kubernetes deployment | The same frontend and API run in Minikube | Pods, Deployments, Services, DNS, probes, and requests/limits. Recover from a bad image or selector. |
| 3. AWS emulation | Order records and receipt files use LocalStack | Begin with Docker-hosted LocalStack. Learn endpoints, dummy AWS credentials, DynamoDB and S3 with CLI/SDK calls. Diagnose a wrong endpoint. |
| 4. Infrastructure as code | Recreate the application's local buckets, table, and queue | First explain plain Terraform and the AWS provider's local endpoints. Then add reusable modules and Terragrunt inputs, dependencies, and separate state. |
| 5. Background work | A worker processes queued orders | SQS messages, acknowledgement, retry, and duplicate handling. Stop the worker, submit orders, then recover. |
| 6. Repeatable configuration | Render and explain application configuration | Kustomize bases/overlays and Helm charts/releases/values. Use an application chart exercise. Keep LocalStack under Docker Compose outside the cluster. |
| 7. GitOps | A committed application change reaches Kubernetes | Argo CD source, destination, sync, health, drift, and Git revert. Transfer management of app manifests deliberately. |
| 8. Service mesh | Route traffic and compare application versions | Istio ingress, routes, sidecars, mTLS, and a canary. Demonstrate traffic routing before adding security policy. |
| 9. Operations | Diagnose and recover the complete order path | Follow one order ID through API, queue, worker, and receipt. Recover from queue, network, rollout, and resource faults. |

Each milestone has teaching, prediction, a small change, verification, one controlled failure, recovery, and a learner explanation.
Keep one primary new concept per exercise. Installation alone does not complete a milestone.
Use topic-specific Teacher.md files and ASD-STE100-based simple explanations beside code.
Refresh readable generated files after saved plans or state change, following the selected inspection convention.

## Resource management boundaries

| Tool | Proposed responsibility |
| --- | --- |
| Minikube CLI | Local cluster lifecycle. |
| Docker | Build application images and run the initial LocalStack container. |
| Terraform | Create the local emulator's buckets, queue, and table. Keep the existing Kubernetes sandbox exercise separate. |
| Terragrunt | Supply module configuration and coordinate Terraform units. Terraform still performs the resource operations. |
| kubectl, initially | Deploy the first app objects while learning Kubernetes. |
| Kustomize / Helm | Render application configuration / package a documented platform release. |
| Argo CD, after adoption | Reconcile the selected application manifests from Git into Kubernetes. |
| Istio | Apply declared traffic and mesh security policy to participating workloads. |
| Application API / worker | Write orders, messages, and receipt contents. Terraform manages infrastructure, not each order. |

Argo CD is a deployment controller, separate from the browser request path.
GitOps does not replace the image build step.
Do not let Terraform and Argo CD manage the same object.
Document any transfer from manual deployment to GitOps before enabling reconciliation.

## Reconcile the supplied reference with our actual lab

The supplied Progressive.md material is a historical design and guide, not proof of deployments.
Keep the numbered task records as the current audit and handover system.
The recent screenshot shows a target architecture; it does not establish a running stack.

Our dated inventory recorded native PowerShell, the existing minikube profile, approximately 14.9 GiB host RAM, and approximately 7.2 GiB Docker daemon memory.
Do not copy the historical WSL/order-processing-lab/8192 MiB command unchanged.
Recheck capacity and component compatibility before changing allocations or installing later platform tools.
Keep the current shell and explicit context unless we deliberately choose and verify a WSL migration.

Keep LocalStack outside Kubernetes to model an external AWS service dependency. Task 012 records the completed early storage setup.
Confirm connectivity from application Pods to that container before adding AWS-backed application behavior.
The host's localhost and a Pod's localhost refer to different network locations.
Select and test endpoints for host CLI/Terraform and Pod SDK calls separately.

Current LocalStack documentation requires an auth token and an assigned license.
Dummy AWS API credentials do not replace the LocalStack activation token.
The selected plan does not deploy LocalStack through Helm. Helm lessons apply to Kubernetes application or platform configuration.
Service availability and API coverage must be checked for the chosen account and pinned version.
Local execution avoids provisioning real AWS resources; LocalStack subscription terms remain separate.

## Later course-plan alignment

- Update the learning plan's goal and ordered course around the application milestones.
- Revise the unstarted stage checklists and teaching route. Preserve historical task IDs and execution evidence.
- Make LocalStack/AWS part of the intended application path, subject to account access and tested connectivity.
- Keep the current foundation checkpoints pending until the learner demonstrates them.
- Define the first small application slice before writing implementation code.

No deployment, resource allocation change, or application implementation was performed for this proposal.

## Sources checked on 2026-10-11

- [Current learning plan](LEARNING_PLAN.md) and [goal index](<0) goals.md>).
- [LocalStack auth token](https://docs.localstack.cloud/aws/getting-started/auth-token/).
- [LocalStack plans and service coverage](https://docs.localstack.cloud/aws/licensing/).
- [LocalStack Helm guide](https://docs.localstack.cloud/aws/customization/kubernetes/deploy-helm-chart/).
- [Terraform with LocalStack](https://docs.localstack.cloud/aws/connecting/infrastructure-as-code/terraform/).
- [Argo CD architecture and reconciliation](https://argo-cd.readthedocs.io/en/stable/).

## Source preparation follow-up: 2026-10-11

[Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records the new working application.
The [source guide](../apps/order-processing/README.md) and [Application Teacher](<../apps/order-processing/Application Teacher.md>) explain the implemented host preview.
This source creates and reads orders in memory. It does not call LocalStack or create cluster resources.
The selected target remains application workloads in Minikube with external LocalStack.
Source verification does not complete Docker, Kubernetes or learner checkpoints.
