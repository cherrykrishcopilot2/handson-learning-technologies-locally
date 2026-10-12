# Stage 8: Identity and persistence

Updated: 2026-10-11 (Asia/Calcutta). Track: extension.
Status: Not started.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../../../../../tracebility-doc/0) task.md>)

## Understand

- [ ] Explain realm/client/user/role, OIDC and authentication versus authorization.
- [ ] Explain StatefulSet, PVC and PostgreSQL persistence.

## Hands-on work

- [ ] Check capacity and select pinned Keycloak/PostgreSQL versions.
- [ ] Add one Keycloak instance and PostgreSQL with persistent storage.
- [ ] Integrate an API token check and role-protected endpoint, then browser login.

## Failure and recovery

- [ ] Diagnose a wrong redirect URI, missing role and unavailable database.
- [ ] Recreate a DB Pod while retaining its PVC and inspect saved data.

## Learning checkpoint

- [ ] Demonstrate login, valid/invalid-token handling and role denial.
- [ ] Demonstrate durable data after Pod recreation.

## Evidence and completion

No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

This single-instance lab does not establish database high availability.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

