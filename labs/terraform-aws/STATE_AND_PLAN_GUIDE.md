# Read the AWS lab's generated files

Terraform owns the original binary plans and JSON state.
The inspection helper creates separate readable views and verifies that original checksums do not change.
JSONC means JSON with comments; its explained copy is not usable as Terraform state.

| Location | Contents |
| --- | --- |
| `Readable Files` | Text views of available create, repair, destroy and recreate plans. |
| `Readable State Files` | Human-readable state and the explained JSONC state copy. |
| `terraform.tfstate` | Original local backend state; excluded from Git. |
| `terraform.tfstate.backup` | Earlier local snapshot written by the backend; not another set of resources. |
| `.terraform.lock.hcl` | Generated provider selection and package checksums; tracked in Git. |
| `.terraform` | Backend/module/provider working data; excluded from Git. |

The assistant refreshes readable copies after each saved plan or state-changing apply.
Absent source files are skipped. A saved plan is a past proposal, not a current API health check.
The state view contains stored values; use verify-resources.ps1 for actual service inspection.

| State field | Meaning |
| --- | --- |
| version / terraform_version | State format / last writing executable version. These are different values. |
| serial / lineage | State revision / identity of this state history. |
| outputs | Declared root outputs and their stored values/types. |
| resources | Managed resource records; three records are expected after this complete creation. |
| module / type / name | Child module address, provider resource type and Terraform local name. |
| instances / attributes | Stored instances and provider-recorded properties. |
| id / arn | Provider identity and Amazon Resource Name; neither implies real AWS deployment. |
| tags / tags_all | Requested labels / effective provider labels. |
| private / schema_version | Provider-internal data / resource schema revision. Do not edit them. |

The generated lock file records `version`, `constraints`, and `hashes` for `registry.terraform.io/hashicorp/aws`.
Version selects the installed provider. Constraints record permitted versions. Hashes verify dependency packages.
`h1:` identifies a package-content hash; `zh:` identifies a package archive hash.
The lock file is generated and tracked. Do not add teaching comments to its original content.
The pinned requirement is in versions.tf; this guide explains the generated file separately.

The S3 bucket name, table name, queue URL, visibility seconds and table key connect state to the source code.
Computed attributes can appear even when they are not declared in HCL.
Empty or null optional fields are provider-recorded values, not instructions to add configuration.
After destroy, no managed resources remain; the source still declares them for a later creation.
During the later Terragrunt transition, preserve the original local state and its lineage.
