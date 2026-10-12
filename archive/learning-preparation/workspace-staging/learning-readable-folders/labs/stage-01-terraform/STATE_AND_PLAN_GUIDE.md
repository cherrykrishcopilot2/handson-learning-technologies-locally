# Read saved plans and Terraform state

[Stage 1 guide](README.md) · [Stage goals](<../../../../../../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md>)

## Why the plan files do not open as code

The actual filenames are create.tfplan, repair.tfplan, and destroy.tfplan.
They are saved plans in a binary format.
They are not HCL source files.
A text editor can report a binary file or display unreadable characters.

Use Terraform show to read them.
These files record proposals from the completed exercise.
They do not show the current cluster.
A saved plan can become stale after another apply changes state.

| File | Proposal from this exercise |
| --- | --- |
| create.tfplan | Create the sandbox namespace. |
| repair.tfplan | Restore the exercise label to baseline without replacing the namespace. |
| destroy.tfplan | Delete the sandbox namespace. |

## Read the prepared copies

After teaching and hands-on practice, the assistant refreshes the readable copies once at the end of the session.
Inspection does not interrupt the lesson or determine whether the hands-on exercise passed.
You can open the copies directly.

| Folder beside the stage code | Files |
| --- | --- |
| Readable Files | create.tfplan.txt, repair.tfplan.txt, destroy.tfplan.txt |
| Readable State Files | terraform.tfstate.txt, terraform.tfstate.explained.jsonc |

JSONC means JSON with Comments.
Use the editor's JSON with Comments language mode for the explained file.
These copies are for learning.
Terraform cannot apply the text views.
The source state file remains JSON without comments.

Git ignores both folders because plan and state views can contain sensitive values.
The script reads available files from the same four source filenames.
It skips files that the exercise has not created yet.

### Optional refresh during your own practice

Run this command from the Stage 1 lab directory when you want to refresh the copies yourself.

```powershell
# Refresh the available plan and state views in their separate readable folders.
# This script does not apply a plan or change cluster resources.
& ./inspect-generated-files.ps1
```

## Inspect a plan directly

```powershell
# Select the installed Terraform executable.
$tf = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'

# Display the saved proposal to create the namespace.
& $tf show -no-color ./create.tfplan

# Display the saved proposal to repair the label.
& $tf show -no-color ./repair.tfplan

# Display the saved proposal to delete the namespace.
& $tf show -no-color ./destroy.tfplan

# Display the current state in a readable format.
& $tf show -no-color ./terraform.tfstate
```

## Read the current state fields

Observed on 2026-10-11 after the Stage 1 destruction:

| Field | Observed value | Meaning |
| --- | --- | --- |
| version | 4 | Version of the state file format, not the executable. |
| terraform_version | 1.16.5 | Executable version that last wrote the snapshot. |
| serial | 6 | Revision number within this state history. It is not a resource count. |
| lineage | A UUID in the actual file | Identity of the state history, not the Kubernetes namespace. |
| outputs | {} | This snapshot contains no stored output values. |
| resources | [] | This snapshot records no managed resources. |
| check_results | null | This snapshot contains no stored check results. |

A UUID is a unique identifier.
The commented local copy preserves the actual lineage value.
The state is empty because the exercise ended with namespace destruction.
A new apply can change the serial, outputs, and resources.

The backup file is an earlier state snapshot.
It is not a second active namespace.
Use a separate inspection command if you need to read it.
Do not replace the current state with that backup to repeat the exercise.

## Read the plan symbols

| Symbol | Meaning |
| --- | --- |
| + | Terraform proposes creation. |
| ~ | Terraform proposes a change in place. |
| - | Terraform proposes deletion. |
| -/+ | Terraform proposes deletion and replacement. |
| known after apply | Terraform cannot determine this value until the action runs. |

Plan reports describe intended changes.
An apply result and a later inspection establish what happened.

## References

- [Terraform show](https://developer.hashicorp.com/terraform/cli/commands/show)
- [Saved plans](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [State purpose](https://developer.hashicorp.com/terraform/language/state/purpose)
