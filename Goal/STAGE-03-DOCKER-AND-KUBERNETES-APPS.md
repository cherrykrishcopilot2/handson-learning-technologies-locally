# Stage 3: Docker and Kubernetes apps

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Frontend and API source prepared; Docker and Kubernetes implementation deferred to the learner session.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain image/tag/container and Pod/Deployment/ReplicaSet relationships.
- [ ] Explain Service selectors, DNS, ports, probes and requests/limits.

## Hands-on work

- [x] Prepare separate order form and Python API source; local HTTP and browser checks passed in Task 014.
- [ ] Review the source with the learner and explain creation, lookup and restart behavior.
- [ ] Preserve the original starter ZIP and package the separate working application for Minikube during the hands-on session.
- [ ] Build frontend/backend images, use explicit-profile image loading and record tags.
- [ ] Adapt scripts for PowerShell and explicit context; deploy the base manually.
- [ ] Port-forward the application Services and verify order creation and status lookup.

## Failure and recovery

- [ ] Diagnose and recover from a bad image tag.
- [ ] Diagnose and recover from a Service selector mismatch.
- [ ] Diagnose and recover from a failing readiness probe.

## Learning checkpoint

- [ ] Explain how Service port 80 reaches backend container port 8080.
- [ ] Demonstrate direct backend access and diagnose each failure.

## Evidence and completion

[Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md) records source preparation and local verification. Read [Application Teacher](<../apps/order-processing/Application Teacher.md>). No application image build, manifest creation or cluster deployment has run.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

The preserved starter reference uses /hello and a later Istio rewrite. The new working application uses /api/orders and same-origin requests in its laptop preview. Select the cluster access route with the learner during the deployment lesson.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.
