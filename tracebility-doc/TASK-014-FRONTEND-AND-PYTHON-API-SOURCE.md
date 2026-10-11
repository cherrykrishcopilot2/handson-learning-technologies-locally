# TASK: 014 - Frontend and Python API source

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.
Previous task: [Task 013](TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md).
Request: create the frontend and Python API, save them, and push to the private learning repository.
User correction: defer Dockerfiles, Kubernetes manifests and other application deployment implementation until the learner returns.
Use simple English based on ASD-STE100, meaningful code comments, topic-specific teaching notes and Mermaid diagrams.
The selected target remains application workloads inside Minikube with LocalStack outside the cluster.

## Implementation

Repository: handson-learning-technologies-locally. Branch: main.
Verified clean starting revision: 59464e7391487501b65e36ed6506660d3ff57225.
This record is saved with the source changes. Its containing Git commit identifies the delivered revision.

| File | Purpose |
| --- | --- |
| [index.html](../apps/order-processing/frontend/index.html) | Accessible create and lookup forms, status and result fields. |
| [app.js](../apps/order-processing/frontend/app.js) | Same-origin HTTP requests, visible errors, timeout and safe text updates. |
| [styles.css](../apps/order-processing/frontend/styles.css) | Responsive layout and visible keyboard focus. |
| [app.py](../apps/order-processing/backend/app.py) | Validate requests, create UUIDs, keep records in memory and read their status. |
| [test_api.py](../apps/order-processing/tests/test_api.py) | Exercise the real HTTP interface and memory restart boundary. |
| [README](../apps/order-processing/README.md) | Local run commands and API routes. |
| [Application Teacher](<../apps/order-processing/Application Teacher.md>) | Where to start, why, what, how, code reading and request/restart diagrams. |

The Python process serves a fixed list of frontend assets for a laptop-only preview.
It binds to 127.0.0.1. No third-party Python dependency is required.
Orders contain item, quantity, order_id, created_at and status created. No worker advances status.
Input requires exactly item and quantity. The server checks types, lengths and request size.
The source has no AWS SDK calls or persistent storage.
README, Stage 3, goals index, proposal, architecture teacher and task indexes distinguish current source from future deployment.

## Execution

Observed local verification:

- Python 3.12.14: five HTTP tests passed. They cover creation/lookup, invalid inputs, body errors, assets/routes and records lost after restart.
- The first sandboxed test attempt failed because Windows denied local socket access (WinError 10013). The authorized rerun outside the sandbox passed all five tests.
- JavaScript syntax check with node --check passed.
- Browser preview at 127.0.0.1:18080: created Notebook with quantity 2 (HTTP 201), read the same order (HTTP 200), and displayed the missing-order error (HTTP 404).
- The temporary preview process was stopped with Ctrl+C; no listening socket remained on port 18080.
- Before the user narrowed scope, Python and Nginx base images were downloaded. They were not used to build or deploy this application.

Observed: the saved repository copy passed all five HTTP tests and the JavaScript syntax check. Git diff --check passed. Publication is performed by the commit and push step; the delivery response records its verified commit.
No application Dockerfile, Compose configuration or Kubernetes manifest was created. No application container, cluster deployment or LocalStack integration was performed.
Existing emulator configuration, credentials and cluster resources were not modified.

## Results

Status: frontend/API source and local verification complete. Deployment and learner explanation remain pending.
Memory storage intentionally loses records after process restart. Status remains created.
The Python HTTP server is a host-local teaching implementation, not a production deployment.
Learner completion is separate from successful agent checks.

### Handover

- Starting point: main; read [Application Teacher](<../apps/order-processing/Application Teacher.md>) Sections 1–3, then follow the source reading route.
- Remaining work: finish the open foundation learner checkpoints; explain and practise this request flow; create Dockerfiles and manifests together when the learner resumes; verify Pod-to-LocalStack networking before storage integration.
- Acceptance: the learner explains input validation, HTTP status versus order status, where records live, and the restart result. Later deployment must demonstrate the same create/lookup behavior from Minikube.
- Authorization/dependencies: source creation and standing learning-repo commit/push are authorized. Docker and Kubernetes implementation is deferred by the latest user instruction. No activation token is needed for this memory-only preview.

### Follow-up: next learning session, 2026-10-11

Verified source delivery: e83ec1000cd4680af4dbbe83b23d82d34a53c03c was pushed to origin/main; local and remote revision matched.
The user asked what to do next. Recommended immediate lesson: read Application Teacher Sections 1–3, trace HTML to JavaScript to Python, then practise create, lookup, unknown ID and process restart using the local preview.
Explain request/response, validation, HTTP status and temporary memory before adding another technology.
Stage 0 and Stage 1 learner checkpoints remain open; revisit those explanations before advancing the infrastructure course.
Later sequence: write Dockerfiles and run containers together; deploy to Minikube; verify the external LocalStack route; add storage, infrastructure provisioning, worker and GitOps in separate lessons.
This follow-up records guidance only. No preview, Docker build, Kubernetes operation, storage integration or learner checkpoint was executed.

### Follow-up: recommended technology order, 2026-10-11

The user asked whether to start Docker/Kubernetes or finish Terraform/Terragrunt first.
Recommendation: finish the short Terraform learner checkpoint (provider, resource, plan, state, apply, drift and destroy); review the application request flow; then write Dockerfiles, build and tag images, load them into the explicit Minikube profile, and learn Deployments/Services through the working application.
After basic Kubernetes behavior is understood, verify the private route to external LocalStack. Use Terraform to create its bucket, table and queue. Introduce Terragrunt to organize reusable Terraform inputs, units and dependencies. Then connect storage/worker behavior, followed by configuration, Argo CD reconciliation, and Istio routing.
Reason: the same application gives each new tool a concrete purpose. Terragrunt is useful for infrastructure organization but is not required for the first application deployment.
Application containers ultimately run inside Minikube. Source editing and initial Docker image builds happen from the laptop; external LocalStack retains its selected placement.
This order is a recommendation, not an accepted course reordering. Existing stage IDs, checklists and pending learner checkpoints remain unchanged.
References: [Kubernetes containers](https://kubernetes.io/docs/concepts/containers/) and [Terragrunt overview](https://docs.terragrunt.com/getting-started/overview/).
No Dockerfile, manifest, runtime operation or infrastructure implementation was performed for this discussion.

Next task: Not assigned.
