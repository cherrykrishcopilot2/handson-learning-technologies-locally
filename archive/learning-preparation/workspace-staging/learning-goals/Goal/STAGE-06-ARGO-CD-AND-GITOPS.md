# Stage 6: Argo CD and GitOps

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Not started.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../../../../../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain Application source/path/revision/destination and AppProject.
- [ ] Explain diff, sync, health, manual/auto-sync, prune and self-heal.

## Hands-on work

- [ ] Resolve Kubernetes compatibility and memory capacity before selecting a pinned Argo CD version.
- [ ] Install non-HA Argo CD and wait for all relevant components; access its UI.
- [ ] Connect the personal repository and adopt app manifests with manual sync first.
- [ ] Replace the starter repoURL and document who manages the Application object.

## Failure and recovery

- [ ] Diagnose an unpushed change and wrong repository path.
- [ ] Observe direct replica drift and reconciliation.
- [ ] Revert a Git change and verify recovery.

## Learning checkpoint

- [ ] Demonstrate a Git change reaching the cluster.
- [ ] Explain Synced versus Healthy and the resource ownership boundary.

## Evidence and completion

No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

Argo CD does not build images. Hosted CI cannot reach laptop Minikube without an explicit connectivity/runner design. Do not let Terraform and Argo manage the same resource.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

