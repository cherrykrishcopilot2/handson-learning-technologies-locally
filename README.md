# Hands-on learning technologies locally

A progressive hands-on course using Docker, Minikube, Terraform, Terragrunt, Kubernetes, Helm, Argo CD, Istio and supporting platform components.

## Start here

- [Stage goals and checklists](<Goal/0) goals.md>): learning progress and completion evidence.

- [Code comment standard](LEARNING_CODE_STANDARD.md): simple explanations beside code.
- [Learning plan](Goal/LEARNING_PLAN.md): ordered stages and completion checkpoints.
- [Stage 1 teaching lesson](<labs/stage-01-terraform/Terraform Teacher.md>): where to start, why, what, and how.
- [Stage 1 Terraform lab](labs/stage-01-terraform/README.md): namespace lifecycle, drift repair and learning exercises.
- [Terraform local AWS lab](labs/terraform-aws/README.md): S3, DynamoDB and SQS resources in external LocalStack.
- [Terraform AWS Resources Teacher](<labs/terraform-aws/Terraform AWS Resources Teacher.md>): continuous teaching, module reading, service checks and the later Terragrunt transition.
- [Task index](<tracebility-doc/0) task.md>): implementation evidence and handover.
- [Source review](tracebility-doc/TASK-001-SOURCE-REVIEW-AND-MINIKUBE-LEARNING-PLAN.md): original planning observations.
- [Reference materials](Knowledge_base/): supplied notes, knowledge base and starter ZIP.

Stage 0 covers workstation tools, the existing Minikube profile, explicit cluster context and cluster readiness. Later stages introduce infrastructure as code, applications, GitOps, routing, identity and operations.

The reference materials describe patterns and historical snapshots; they are not proof of current deployed configuration. Preserve the original starter ZIP and adapt a separate working variant during the appropriate stage.

This is a local learning environment. Follow the learning plan's ownership boundaries and inspect existing workloads before changing cluster resources.

## Application architecture

Read [Application Architecture Teacher](<Goal/Application Architecture Teacher.md>) for placement, technology roles and connection diagrams. The selected design puts the application in Minikube and LocalStack outside the cluster. [LocalStack lab](labs/localstack/README.md) records the working storage setup.

## First application source

The [order-processing frontend and Python API](apps/order-processing/README.md) create orders and read their status using temporary memory.
Read [Application Teacher](<apps/order-processing/Application Teacher.md>) for the study route and request diagrams.
The laptop preview uses Python only. Dockerfiles, images, Kubernetes manifests and deployment wait for the hands-on session.
[Task 014](tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records verification and handover.

## Preparation archive and skill source

[Learning preparation archive](archive/learning-preparation/README.md) preserves earlier drafts, delivery helpers and the verified application screenshot.
Use labs, apps and Goal for current learning work. Archive scripts are historical records, not the next lesson's commands.
[Documentation skill source](docs/skills/README.md) and the imported workspace audit are versioned here.
[Task 016](tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records the consolidation.

## Order Processing Lab architecture

This diagram shows the planned application path. The frontend, API, worker, and Istio connections are not deployed yet.
The S3 bucket, DynamoDB table, and SQS queue are running in the external LocalStack container.
LocalStack emulates the AWS service APIs on the laptop. It runs outside Minikube.

```mermaid
flowchart LR
  B["1. Laptop browser"]
  I["2. Istio ingress gateway<br/>Planned"]
  F["3. Frontend Deployment and Service<br/>Planned"]
  A["4. Python API Deployment and Service<br/>Planned"]
  W["5. Python worker Deployment<br/>Planned"]
  C["6. Istio control plane<br/>Planned"]
  D["7. DynamoDB orders API<br/>Running in LocalStack"]
  Q["8. SQS jobs API<br/>Running in LocalStack"]
  S["9. S3 receipts API<br/>Running in LocalStack"]

  B -->|"Open the application"| I
  I -->|"Route web requests"| F
  F -->|"Return web files"| B
  B -->|"Submit order or check status"| I
  I -->|"Route API requests"| A
  A -->|"Create or read order"| D
  A -->|"Send processing job"| Q
  Q -->|"Worker receives job"| W
  W -->|"Update order status"| D
  W -->|"Save receipt file"| S
  W -->|"Delete completed job"| Q
  C -.->|"Configure service proxies"| F
  C -.->|"Configure service proxies"| A
  C -.->|"Configure service proxies"| W
```

Solid arrows show requests, responses, or job flow.
Dotted arrows show planned Istio proxy configuration.
The browser sends an order through the gateway to the API.
The API stores order data in DynamoDB and sends a job to SQS.
The worker reads the job, updates DynamoDB, saves a receipt in S3, then deletes the job.
The current application source uses temporary memory. It does not yet use these LocalStack services.

Start with [the application architecture lesson](<Goal/Application Architecture Teacher.md>), then follow the [Terraform AWS lesson](<labs/terraform-aws/Terraform AWS Resources Teacher.md>) and [Terragrunt lesson](labs/terragrunt/terragrunt-teacher.md).
