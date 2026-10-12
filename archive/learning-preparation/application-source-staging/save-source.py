"""Copy the reviewed source and update only the related learning documents."""
from pathlib import Path
import shutil
import sys

root = Path(sys.argv[1]).resolve()
source = Path(__file__).resolve().parent
destination = root / "apps/order-processing"
files = ["backend/app.py", "frontend/index.html", "frontend/app.js", "frontend/styles.css",
         "tests/test_api.py", "README.md", "Application Teacher.md"]
for name in files:
    target = destination / name
    if target.exists():
        raise RuntimeError(f"Refuse to overwrite existing application source: {target}")
for name in files:
    target = destination / name
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source / name, target)

def replace(name, old, new):
    path = root / name
    text = path.read_text(encoding="utf-8-sig")
    if old not in text:
        raise RuntimeError(f"Expected document text missing: {name}: {old}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")

def append(name, text):
    path = root / name
    path.write_text(path.read_text(encoding="utf-8-sig").rstrip() + "\n\n" + text.strip() + "\n", encoding="utf-8")

append("README.md", """## First application source

The [order-processing frontend and Python API](apps/order-processing/README.md) create orders and read their status using temporary memory.
Read [Application Teacher](<apps/order-processing/Application Teacher.md>) for the study route and request diagrams.
The laptop preview uses Python only. Dockerfiles, images, Kubernetes manifests and deployment wait for the hands-on session.
[Task 014](tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records verification and handover.""")
replace("Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md", "Status: Not started.",
        "Status: Frontend and API source prepared; Docker and Kubernetes implementation deferred to the learner session.")
replace("Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md", "- [ ] Preserve the original starter ZIP and create a Minikube working variant.",
        "- [x] Prepare separate order form and Python API source; local HTTP and browser checks passed in Task 014.\n- [ ] Review the source with the learner and explain creation, lookup and restart behavior.\n- [ ] Preserve the original starter ZIP and package the separate working application for Minikube during the hands-on session.")
replace("Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md", "- [ ] Port-forward each Service and verify backend /hello.",
        "- [ ] Port-forward the application Services and verify order creation and status lookup.")
replace("Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md", "No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.",
        "[Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records source preparation and local verification. Read [Application Teacher](<../apps/order-processing/Application Teacher.md>). No application image build, manifest creation or cluster deployment has run.")
replace("Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md", "The frontend API button depends on the Istio /api/hello rewrite introduced in Stage 7. Test the backend directly in this stage.",
        "The preserved starter reference uses /hello and a later Istio rewrite. The new working application uses /api/orders and same-origin requests in its laptop preview. Select the cluster access route with the learner during the deployment lesson.")
replace("Goal/0) goals.md", "[Stage 3: Docker and Kubernetes apps](STAGE-03-DOCKER-AND-KUBERNETES-APPS.md) — not started",
        "[Stage 3: Docker and Kubernetes apps](STAGE-03-DOCKER-AND-KUBERNETES-APPS.md) — application source verified locally; Docker/Kubernetes deferred")
append("Goal/0) goals.md", """Application source is prepared in [Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md).
Read [Application Teacher](<../apps/order-processing/Application Teacher.md>) before the next application exercise.
Dockerfiles and Kubernetes implementation are deferred at the user's request. Stage 0 and Stage 1 learner checkpoints remain open.""")
replace("Goal/Application Architecture Teacher.md", "| Serve the order form. Browser code calls the API. | Planned |",
        "| Serve the order form. Browser code calls the API. | Source and host preview verified in Task 014; Pod deployment planned |")
replace("Goal/Application Architecture Teacher.md", "| Validate orders; call DynamoDB and SQS APIs. | Planned |",
        "| Validate orders; later call DynamoDB and SQS APIs. | Memory-only Python source verified in Task 014; AWS SDK and Pod deployment planned |")
replace("Goal/Application Architecture Teacher.md", "The order application, Argo CD, Istio and Pod-to-LocalStack integration remain planned.",
        "Task 014 adds frontend and memory-only Python API source with a verified laptop preview.\nRead [Application Teacher](<../apps/order-processing/Application Teacher.md>) for the current request path.\nApplication containers, Kubernetes manifests, Argo CD, Istio and Pod-to-LocalStack integration remain planned.\nThe user requested doing Docker and Kubernetes implementation together in a later hands-on session.")
replace("Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md", "The next application slice is a simple order form and API running in Docker.",
        "Task 014 prepares the simple order form and API source with a laptop-only Python preview.\nDockerfiles, image builds and Kubernetes manifests wait for the learner's hands-on session.")
append("Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md", """## Source preparation follow-up: 2026-10-11

[Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records the new working application.
The [source guide](../apps/order-processing/README.md) and [Application Teacher](<../apps/order-processing/Application Teacher.md>) explain the implemented host preview.
This source creates and reads orders in memory. It does not call LocalStack or create cluster resources.
The selected target remains application workloads in Minikube with external LocalStack.
Source verification does not complete Docker, Kubernetes or learner checkpoints.""")
replace("tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md", "Next task: Not assigned.",
        "### Follow-up: 2026-10-11\n\nThe user requested frontend and Python API source and then deferred Dockerfiles and Kubernetes implementation until the learning session. [Task 014](TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records that implementation. The selected Minikube/external-LocalStack target remains unchanged.\n\nNext task: 014 - Frontend and Python API source.")
index = root / "tracebility-doc/0) task.md"
index.write_text(index.read_text(encoding="utf-8-sig").rstrip() + "\n| 014 | Frontend and Python API source | Source and local checks complete; Docker/Kubernetes deferred | 2026-10-11 | [Task 014](TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) |\n", encoding="utf-8")
task = root / "tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md"
if task.exists():
    raise RuntimeError("Task 014 already exists")
task.write_text("""# TASK: 014 - Frontend and Python API source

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

The saved repository copy is checked again before commit. Publication is performed by the commit and push step; the delivery response records its verified commit.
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

Next task: Not assigned.
""", encoding="utf-8")
print("Saved seven source/teaching files and updated the related goal/task documents.")
