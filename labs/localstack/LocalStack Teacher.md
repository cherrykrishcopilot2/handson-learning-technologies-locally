# LocalStack Teacher: authentication and a second laptop

## Start here

LocalStack emulates AWS services. Minikube runs a local Kubernetes cluster.
The LocalStack activation token identifies your licensed LocalStack account.
It does not contain your Minikube cluster or your application data.

This lesson describes the proposed setup. LocalStack activation and storage tests are pending.

## Where each item belongs

| Item | Location | What to do on the second laptop |
| --- | --- | --- |
| Application code, manifests, Terraform, setup scripts and version pins | Git repository | Clone the repository. Use the same tested versions. |
| Developer activation token | Local credential store on each laptop | Sign in to LocalStack. Save the token locally again. |
| Token for automated tests | GitHub Actions secret, if CI is added | The workflow passes the secret to its LocalStack process. |
| S3 objects, database records and Kubernetes volume data | Local runtime storage | Recreate sample data, or explicitly export and restore required data. |

GitHub Actions secrets are inputs for workflows. They are not a credential download service for your laptop. The GitHub secret API returns metadata, not the saved value.
Keep actual tokens out of tracked files, even in a private repository.
Use a password manager if you need your own secure copy available across devices.
For local use, configure your developer token through your LocalStack account on each laptop.
For future CI, use the appropriate CI token and account entitlement. CI has not been configured in this task.

## Why the encrypted Windows file stays on one laptop

The proposed Windows command uses Read-Host -AsSecureString and Export-Clixml.
Windows protects that file with encryption tied to your user account and computer.
Copying auth-token.clixml to another computer will not make it usable there.
Run the hidden-input save command again on the second Windows laptop.
For Linux or macOS, use the LocalStack CLI authentication and system keyring. Do not assume Export-Clixml provides Windows encryption on those systems.

## How the setup becomes portable

```mermaid
flowchart TD
    Git[Git repository: code and setup] -->|Clone| A[Laptop A]
    Git -->|Clone| B[Laptop B]
    Account[Your LocalStack account] -->|Authenticate locally| CA[Credential store on A]
    Account -->|Authenticate locally| CB[Credential store on B]
    CA -->|Activate| LA[LocalStack on A]
    CB -->|Activate| LB[LocalStack on B]
    A -->|Recreate from configuration| KA[Minikube on A]
    B -->|Recreate from configuration| KB[Minikube on B]
```

Arrows describe the source of each setup input. This chart is a target design.
The two clusters are separate instances. Git does not synchronize their live state.

On the second laptop:

1. Install the documented prerequisites. Check its memory and CPU capacity.
2. Clone this repository and use the tested tool and image versions.
3. Authenticate LocalStack locally. Do not copy the encrypted Windows token file.
4. Create Minikube and LocalStack using the setup files as they become available.
5. Recreate infrastructure and sample data. Verify the same lab checks.

The goal is the same reproducible lab behavior. Machine paths, addresses and runtime IDs can differ.
Do not transfer Terraform state as a substitute for recreating a different cluster. State records resource identities for the original target.
If you need actual data from the first laptop, plan a separate export and restore. Snapshot features and service coverage depend on the LocalStack plan and version.

## Check your understanding

Does cloning the repository copy a running cluster? No. It copies the files needed to recreate it.
Does saving a token locally prevent another installation? No. Authenticate on the other laptop too.
Does an Actions secret automatically reach a local terminal? No. A workflow must explicitly use it.

## Current handover

The official image has downloaded. No successful activation or storage test has been established.
Token setup and account plan confirmation remain pending. The reply "ok" does not confirm that the token was saved.
After storage setup, resume the Terraform Teacher lesson. Learner checkpoints remain pending.

## Sources

- [LocalStack token types and authentication](https://docs.localstack.cloud/aws/getting-started/auth-token/)
- [GitHub repository secret API](https://docs.github.com/en/rest/actions/secrets#get-a-repository-secret)
- [Use secrets in Actions workflows](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets)
- [Windows encrypted CLIXML limitations](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/export-clixml?view=powershell-7.5)
- [LocalStack persistence](https://docs.localstack.cloud/aws/developer-tools/snapshots/persistence/)
