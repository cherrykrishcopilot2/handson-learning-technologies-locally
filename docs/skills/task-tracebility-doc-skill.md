---
name: task-tracebility-doc
description: Maintain task documentation automatically during substantive conversations on any topic, including explanations, planning, decisions, implementation, testing and follow-up. Create tracebility-doc first, keep numbered task records and tasks.md updated, and record handover without requiring the user to repeat a documentation request.
---

# Task traceability, audit and handover

Create a record that lets another person understand what was requested, what changed, what actually ran, what remains unresolved, and where to continue. Use the project's existing conventions and the user's current instructions. This skill supplies a document workflow; it does not restore superseded project instructions or authorize deployments, publication, commits, or messages.

## Continuous documentation preference

The user wants this workflow applied throughout conversations on **any topic** without typing `$task-tracebility-doc` or repeating a request to maintain task files. When this skill is available, apply it alongside the substantive task or explanation, not only when documentation is explicitly requested. Keep records current as requests, decisions, implementation, tests, results or open questions change.

- At the first substantive exchange, identify the active writable workspace and create `tracebility-doc` there if absent. Use the same directory for subsequent exchanges in that workspace. Do not create directories in each repository subfolder or duplicate records across worktrees without a reason.
- Create or update `tracebility-doc/tasks.md` as a compact index with task ID, topic, status, last-updated date and a relative link to its numbered record.
- Create `tracebility-doc/TASK-###-SPECIFIC-TASK-NAME.md` for a distinct topic/task. Continue updating its existing record during related discussion, corrections and implementation; do not create a new file for every message. Record a meaningful dated follow-up before finishing each substantive turn.
- Include conceptual discussions and plans. For explanation-only tasks, record the question, the useful explanation/decision, sources when relevant and remaining questions. State that no implementation was performed. A completed explanation does not mean a proposed implementation is complete.
- Do not add empty records for greetings, duplicate context or messages with no new task information. Keep short exchanges concise in the current record rather than repeating the whole conversation.
- Resume from accessible task files in a new chat; do not claim access to another chat's full history. If no writable workspace is available, ask for the documentation location once and continue useful discussion while awaiting it. Never claim a file was saved if it was not.
- Maintain this preference until the user requests a different location, pauses documentation or opts out. Follow narrower instructions for the current turn without changing unrelated records.

This is an instruction workflow during active turns, not a background listener or scheduler. Automatic skill selection depends on the host making the skill available and selecting it; do not promise that it captures every chat or runs while idle.

## Choose the record and task ID

1. Identify the actual repository and branch, the requested scope, and the latest relevant task record. Read nearby task documents before selecting an ID or declaring prior work complete.
2. Default to the user-requested `tracebility-doc/TASK-###-SPECIFIC-TASK-NAME.md`, a sequential ID padded to at least three digits, an uppercase descriptive filename, and heading `TASK: ### - <specific task name>`. Reuse an existing `tracebility-doc` directory. If older audit files are elsewhere, read/link them as prior evidence without moving them or overwriting their historical numbering. If the user explicitly chooses another path or naming convention, follow it.
3. Select the next unused ID from existing task files, accounting for parallel work. Do not overwrite another task or renumber historical records. A planned successor named in a footer is not proof that its document or implementation exists.
4. Update the existing document for corrections or continuation of the same task. Use a new record for a distinct implementation or decision. Add dated follow-ups when the outcome changes; preserve the earlier observed result as historical evidence.
5. Link the preceding task and update its planned successor when needed. Explain changes to the planned sequence briefly instead of rewriting history. Update `tracebility-doc/tasks.md` with the current status and last-updated date after updating a task record. This Markdown index is the requested entry point; no separate tracking service is required.

## Write the UIER record

Use these four sections. Keep simple documentation tasks short; include operational detail where it is needed for reproduction or handover.

### Understanding

- Record the request, purpose, scope, date/timezone, and relevant constraints.
- Explain the decision and reasons when there are alternatives. Distinguish the selected decision from options still being discussed.
- Identify assumptions and missing information that affect the outcome. Do not infer deployed state from configuration alone.

### Implementation

- Identify the repository, branch, relevant paths, base or tested commit, and implementation commit IDs when verified. Record uncommitted work explicitly; never invent a commit or imply it was pushed.
- State what changed and why. Include representative configuration or commands only when they help explain or reproduce the implementation; explain their effect and expected outcome.
- Link changed files and the relevant evidence. Use relative links inside portable repository documents where appropriate; use absolute local file links in chat responses.
- Avoid copying sensitive values into the audit. Describe configuration roles without recording credentials, access tokens, or private keys.

### Execution

- Record actions actually performed, their order when significant, the execution environment, exact tested revision when available, and the observed result.
- Separate **Observed**, **Configured**, **Planned**, **User-provided evidence**, and **Illustrative expected output**. Do not present example commands or expected output as an executed result.
- Include meaningful tests, failed gates, errors, attempted fixes and the final state. Do not manufacture tests for a prose-only change; record the relevant document/link/diff review instead.
- Preserve evidence paths, run URLs/IDs, timestamps, artifact identities and checksums when relevant and available. State missing or truncated evidence explicitly.
- For security scans, label **Local scan** and **GitHub Actions scan** separately. Include scanned image tag/digest, date, scanner/version, severity counts and gate outcome; for Actions, include the tested commit and run link/ID. A report upload is not a passing release gate, and a scan of one image does not approve a different image.
- If an independent review was performed, record its actual scope, findings, resolutions and outcome. Do not claim review occurred or require a separate reviewer for every minor edit.

### Results

- State whether the task is complete, partial, blocked, or planned, and the evidence supporting that status. Distinguish implementation, validation, publication and deployment outcomes when they are separate.
- Record unresolved failures, external dependencies and limits. A successful build does not establish successful publication or runtime acceptance.
- Add a concise UIER recap when it improves readability.
- Include the handover below and finish with `Next task: ### - <specific next task name>`. If no successor is agreed, finish with `Next task: Not assigned.` rather than inventing an approved task.

## Make the handover actionable

Put a **Handover** subsection inside Results. Include the details needed to resume without replaying the entire chat:

- **Starting point:** repository/path, branch, verified commit or uncommitted changes, and key documents/artifacts to read first.
- **Remaining work:** concrete steps in dependency order, including any blockers and the input needed to resolve them.
- **Acceptance:** observable checks or evidence that would establish success; separate a proposed check from one already completed.
- **Authorization/dependencies:** decisions, permissions, access or external changes still required. A task footer does not authorize executing the next task.

Keep the next-task name consistent with the handover. If a new user request takes the planned successor ID, add a dated note and move the earlier planned work to the next available ID. Do not create empty successor documents merely to reserve numbers.

## Minimal template

Replace the explanatory placeholders with verified information. Omit optional detail that does not apply.

```markdown
# TASK: 012 - <specific task name>

## Understanding

Date/timezone: <recorded date and timezone>
Request and scope: <what is being handled and why>
Previous task: <link or none>

## Implementation

Repository/branch: <verified location and branch>
Revision: <base/tested/implementation commit, or explicitly uncommitted>
Changes and reasons: <files, configuration, decisions>

## Execution

Observed: <actions, checks and actual outcomes>
Evidence: <resolving links, run IDs or relevant artifact identities>
Planned or illustrative: <only if applicable, clearly labeled>

## Results

Status: <complete / partial / blocked / planned, with supporting evidence>
Limitations: <remaining failures or dependencies, or none observed>

### Handover

- Starting point: <path, branch, revision and first evidence to read>
- Remaining work: <concrete next steps or none>
- Acceptance: <checks that would establish the next task's success>
- Authorization/dependencies: <outstanding requirements or none>

Next task: 013 - <planned successor name, not a claim of execution>
```

## Check before delivery

- Confirm the task ID/path, UIER sections, status and successor are consistent.
- Confirm `tracebility-doc/tasks.md` links to the current task with the correct status/date and that related discussion updates the existing topic record.
- Verify local evidence links and any reported Git revision/branch against available records.
- Check that actual outcomes are distinct from configuration, plans, examples and user-supplied screenshots.
- Ensure the handover identifies a usable starting point and unresolved work without overstating completion.
- Preserve earlier failures and evidence; correct inaccuracies transparently.
- Report the saved file and a short summary. Do not imply installation, commit, push or deployment without execution evidence.
