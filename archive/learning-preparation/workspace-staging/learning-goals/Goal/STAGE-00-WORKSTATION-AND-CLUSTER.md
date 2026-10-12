# Stage 0: Workstation and cluster

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Runtime checks complete; learner checkpoint pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../../../../../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain Docker client versus daemon and Minikube driver versus node container runtime.
- [ ] Identify the cluster, identity and namespace selected by a kubecontext; explain explicit command targeting.
- [ ] Explain resource allocation and Running versus Ready.

## Hands-on work

- [x] Inventory tools and record exact versions.
- [x] Select and start the existing minikube profile without rebuilding it.
- [x] Verify the node and core system Pods are Ready using explicit context.
- [x] Record existing workloads and resource usage separately from core readiness.

## Failure and recovery

- [x] Demonstrate a wrong-context failure and successful retry with the correct context.
- [ ] Repeat and explain the diagnosis independently.

## Learning checkpoint

- [ ] Explain which cluster each command targets without copying the instructions.
- [ ] Explain the Docker driver/containerd runtime distinction and Running versus Ready.

## Evidence and completion

[Task 003: executed runtime checks](<../../../../../tracebility-doc/TASK-003-STAGE0-WORKSTATION-AND-CLUSTER.md>). Learner checkpoint remains pending.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

Runtime evidence from 2026-10-11: existing minikube profile started with 3 CPUs/3072 MiB; node and eight kube-system Pods Ready; wrong-context command failed and explicit minikube retry succeeded. These are historical snapshots. Existing ARC controller/listener failures remain unresolved; this stage did not repair them. Reassess memory before adding later components.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

