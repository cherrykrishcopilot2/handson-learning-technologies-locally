# TASK: 013 - Application placement and connections

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.
Previous task: [Task 012](TASK-012-LOCALSTACK-SETUP-AND-PORTABILITY.md).
The user selected the external-service pattern and requested a new record, simple explanations, placement tables and flowcharts.
Use English based on ASD-STE100. Do not claim complete certified conformance.

### Selected placement

| Location | Technologies | Reason |
| --- | --- | --- |
| Inside Minikube | Kubernetes application Deployments/Services, frontend, Python API, worker, later Argo CD and Istio | Learn application deployment, reconciliation and traffic management. |
| Outside Minikube, inside Docker | LocalStack with S3, SQS and DynamoDB APIs | Model external AWS-style application dependencies. |
| Laptop tools | PowerShell, Docker Compose, Docker image builds, Minikube CLI, kubectl, lstk, Terraform, Terragrunt, Helm and Kustomize | Build, configure, provision and inspect the lab. |
| GitHub | Git remote; optional later Actions and registry delivery | Version configuration and teach a separate delivery workflow. |
| Later cluster extensions | Keycloak, PostgreSQL/PVC, TLS, RBAC, NetworkPolicy and observability | Teach identity, persistence and operations separately. |

EKS provides managed Kubernetes. It is not an external data service like S3, SQS or DynamoDB.
Minikube provides the local Kubernetes learning cluster; it does not fully emulate EKS.

### Target boundary diagram

```mermaid
flowchart LR
    USER["Laptop browser"] -->|"HTTP; later ingress routing"| APP
    subgraph K["Inside Minikube: selected future layout"]
        APP["Frontend, Python API and worker: Kubernetes workloads"]
        ARGO["Argo CD: deployment reconciliation"]
        ISTIO["Istio: gateway and mesh traffic"]
        ARGO -.->|"manage declared app objects"| APP
        ISTIO -.->|"route and protect participating traffic"| APP
    end
    subgraph D["Outside Minikube: Docker container"]
        LS["LocalStack: S3 objects, SQS messages, DynamoDB records"]
    end
    APP -->|"AWS SDK calls: Pod endpoint still to verify"| LS
    GIT["GitHub: versioned configuration"] -.->|"read desired state"| ARGO
    TG["Laptop Terragrunt"] -.->|"inputs and dependencies"| TF
    TF["Laptop Terraform"] -.->|"provision bucket, queue and table"| LS
    COMPOSE["Laptop Docker Compose"] -.->|"manage emulator container"| LS
```

Solid arrows show runtime requests. Dotted arrows show management actions.
This chart is a target. It is not evidence that application workloads have been deployed.
The full technology table and separate request/deployment diagrams are in [Application Architecture Teacher](<../Goal/Application Architecture Teacher.md>).

## Implementation

Repository: handson-learning-technologies-locally. Branch: main.
Verified starting revision: 3652536d228a8520823b82c16d3700924fc5251c.
Added the architecture teacher with reading route, definitions, placement table, request diagram, management diagram and understanding checks.
Updated the application proposal, learning plan, LocalStack teacher, README, goals and task indexes to reference this selected boundary.
The proposal filename remains stable to preserve links. Its status now identifies the selected placement.
Preserved stage numbering and historical execution evidence. No learner checkpoint was completed.

## Execution

Observed: repository main was clean at the starting revision. Read prior plans, project instructions and task evidence.
Checked official AWS EKS, Argo CD and Minikube documentation.
Task 012 is the evidence for activated LocalStack and S3/DynamoDB checks; those tests were not rerun here.
Minikube host-access documentation confirms that a host loopback-only binding is insufficient for direct Pod-to-host access.
Current Pod-to-LocalStack connectivity remains unverified.
Reviewed Markdown links, fences and diagram boundaries. Git diff checks provide the pre-commit review.
No live deployment, network change, service relocation, Terraform operation or credential change was performed.
Publication evidence is the resulting Git commit and remote push output.

## Results

Status: architecture decision and learning documentation complete; application implementation remains planned.
LocalStack will remain outside Minikube for the selected course design.
The learner can follow one order and one deployment change through separate diagrams.
The architecture is a learning analogy. It does not establish production AWS durability or security equivalence.

### Handover

- Starting point: [Architecture Teacher](<../Goal/Application Architecture Teacher.md>) and [application plan](../Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md).
- Remaining work: finish the Terraform learner checkpoint, build the first small application, deploy to Minikube, then select and verify a Pod-reachable LocalStack endpoint.
- Acceptance: the learner explains placement and ownership; future integration demonstrates a Pod writing and reading local storage through the selected endpoint.
- Authorization/dependencies: selected architecture and documentation are authorized. Standing learning-repo commit/push permission applies. Runtime networking is a later implementation step.
- Ownership: Compose manages LocalStack; Terraform manages emulated infrastructure; Argo CD later manages app objects. Avoid duplicate management of the same resource.

Sources: [Amazon EKS](https://docs.aws.amazon.com/eks/latest/APIReference/Welcome.html), [Argo CD](https://argo-cd.readthedocs.io/en/stable/), [Minikube host access](https://minikube.sigs.k8s.io/docs/handbook/host-access/).

### Follow-up: 2026-10-11

The user requested frontend and Python API source and then deferred Dockerfiles and Kubernetes implementation until the learning session. [Task 014](TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records that implementation. The selected Minikube/external-LocalStack target remains unchanged.

Next task: 014 - Frontend and Python API source.
