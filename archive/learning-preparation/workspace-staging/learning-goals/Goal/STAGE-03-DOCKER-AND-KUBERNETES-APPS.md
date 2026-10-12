# Stage 3: Docker and Kubernetes apps

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Not started.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../../../../../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain image/tag/container and Pod/Deployment/ReplicaSet relationships.
- [ ] Explain Service selectors, DNS, ports, probes and requests/limits.

## Hands-on work

- [ ] Preserve the original starter ZIP and create a Minikube working variant.
- [ ] Build frontend/backend images, use explicit-profile image loading and record tags.
- [ ] Adapt scripts for PowerShell and explicit context; deploy the base manually.
- [ ] Port-forward each Service and verify backend /hello.

## Failure and recovery

- [ ] Diagnose and recover from a bad image tag.
- [ ] Diagnose and recover from a Service selector mismatch.
- [ ] Diagnose and recover from a failing readiness probe.

## Learning checkpoint

- [ ] Explain how Service port 80 reaches backend container port 8080.
- [ ] Demonstrate direct backend access and diagnose each failure.

## Evidence and completion

No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

The frontend API button depends on the Istio /api/hello rewrite introduced in Stage 7. Test the backend directly in this stage.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

