# TASK: 011 - Add learning diagrams and generic project names

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.
The user requested a Mermaid architecture chart in the application learning proposal.
They requested removal of the former project branding throughout the repository.
They also requested Mermaid flowcharts in Teacher.md files whenever a chart helps them understand.
Continue using explanations based on ASD-STE100 Simplified Technical English.
Previous task: [Task 010](TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md).

## Implementation

Repository: handson-learning-technologies-locally, branch main.
Starting revision: de40631b824f532b88295a39dadb821f3b695b7d.
Selected name: Order Processing Lab. Example identifiers use order-processing-lab.
Renamed the [proposal](../Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md).
Added a target architecture chart that separates application traffic from GitOps and infrastructure management.
Added drift and lifecycle flowcharts in [Terraform Teacher.md](<../labs/stage-01-terraform/Terraform Teacher.md>).
Recorded the diagram convention in AGENTS.md and LEARNING_CODE_STANDARD.md.
Updated matching names and links in the current documents and imported reference notes.
Renamed and rebuilt the starter archive as order-processing-local-platform.zip.
Adapted all 41 text entries and their paths consistently.
Marked the references as adapted copies. Illustrative hostnames use orders.example.test.
Replaced local absolute workspace descriptions with repository-relative wording where the parent directory retains its original name.
The parent directory is outside this repository and was not renamed.
Existing Terraform HCL, live resources, and generated plans/state were not changed.
Historical Git commits were not rewritten.

## Execution

Observed: read project instructions, task records, the proposal, the teaching lesson, and name matches in tracked sources.
Read the starter archive entry list before adapting it.
An initial broad search returned excessive output; a repository-relative search identified the affected files.
Reviewed diagram boundaries and labelled arrows against the documented architecture and exercise.
Verified: the prepared archive contains 41 unique entries, and former project identifiers are absent from its paths and text. Verified: the proposal has one Mermaid chart, the teacher lesson has three, and code fences are balanced. Reviewed chart labels and connections in source; no rendered preview was produced. Git diff and link checks provide the final pre-commit review. Publication evidence is available in Git history and the remote after push.
No lab resource operation is required for this documentation change.

## Results

Status: complete for diagrams and generic project names.
The application proposal remains pending agreement. Learner checkpoints remain open.
The starter remains a reference for Kind; this task does not migrate or deploy that starter.

### Handover

- Starting point: renamed application proposal and Terraform Teacher.md.
- Remaining work: continue the current lesson and decide whether to adopt the proposed application course.
- Acceptance: charts explain the target system and practice steps; current project names and links are consistent.
- Authorization/dependencies: the user authorized naming and diagram changes. Standing commit/push permission applies.

Next task: Not assigned.
Follow-up 2026-10-11: The user requested early LocalStack setup. [Task 012](TASK-012-LOCALSTACK-SETUP-AND-PORTABILITY.md) records preparation and second-laptop portability. The earlier learning handover remains pending.
