# Read the provider lock file

[Lock file](<../../../../../../labs/stage-01-terraform/.terraform.lock.hcl>) · [Stage 1 guide](README.md)

Terraform generated this file during init.
It records the provider selection and package checksums.
A checksum is a value calculated from file contents.

## Read each part

| Line or group | Meaning |
| --- | --- |
| First comment | Terraform identifies the file as generated output. |
| Second comment | A later init command can replace manual changes. |
| provider block | The quoted address identifies the HashiCorp Kubernetes provider in the Terraform Registry. |
| version = "3.3.0" | Terraform selected this exact provider version. |
| constraints = "3.3.0" | The configuration permitted this provider version when Terraform generated the file. |
| hashes = [ | Start the list of accepted package checksums. |
| h1: entry | This checksum describes package contents. Init recorded it for the installed package. |
| Each zh: entry | This checksum describes a provider ZIP archive. Different archives can support different operating systems or processors. |
| ] | End the checksum list. |
| } | End the provider block. |

Each checksum entry is an accepted package identity.
The file does not identify each ZIP entry's target operating system beside its checksum.

## What the lock file controls

Keep this file in Git.
Terraform uses it to select and check provider packages during later initialization.
[versions.tf](versions.tf) sets the version constraints.
The lock file records the selected provider version within those constraints.

This file does not pin the Terraform executable.
The required_version setting in versions.tf checks the Terraform executable version.

## Change a version deliberately

First change the provider version constraint.
Then run init with the -upgrade option.
Review the new version and checksums before you commit the lock file.
Run validation and the relevant exercise again.

See [HashiCorp's lock file documentation](https://developer.hashicorp.com/terraform/language/files/dependency-lock) for the complete behavior.
