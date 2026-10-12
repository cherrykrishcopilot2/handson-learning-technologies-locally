# Stage 7: Istio and traffic

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Not started.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../../../../../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain sidecar/control plane and Gateway versus VirtualService.
- [ ] Explain rewrite, DestinationRule subsets and weighted routes.

## Hands-on work

- [ ] Resolve compatibility/capacity and install a pinned Istio version.
- [ ] Declare namespace injection in app manifests and recreate Pods; verify sidecars.
- [ ] Route / to frontend and /api/ to backend using the required rewrite.
- [ ] Add the starter v1/v2 canary routes.

## Failure and recovery

- [ ] Diagnose and recover from a wrong route/subset and resulting 404/503.
- [ ] Diagnose and recover from a missing sidecar.

## Learning checkpoint

- [ ] Demonstrate the browser API button through ingress and healthy v1/v2 routes.
- [ ] Record enough traffic samples to explain the approximate 90/10 split, counting failures.

## Evidence and completion

No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

The starter v2 uses the same image with APP_VERSION=v2. This is a routing experiment; a genuinely different image belongs to a later release exercise.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

