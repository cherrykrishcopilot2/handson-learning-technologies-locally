# LocalStack Teacher: authentication and a second laptop

## Start here

LocalStack emulates AWS services. Minikube runs a local Kubernetes cluster.
The LocalStack activation token identifies your licensed LocalStack account.
It does not contain your Minikube cluster or your application data.

The Docker storage setup is now running on the first laptop.
The second-laptop diagram below remains a target design.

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

## Read the installed lab files

Start with README.md. Then read these files in order:

| File | Purpose |
| --- | --- |
| install-lstk.ps1 | Download the official Windows x64 CLI and verify its checksum. Add its folder to your user PATH. |
| compose.yaml | Select the image digest, local gateway, services and resource limits. |
| start-localstack.ps1 | Decrypt the local token, start the container and wait for its gateway. |
| verify-storage.ps1 | Select this lab's running container and send the Python exercise into it. |
| verify-storage.py | Create sample storage resources. Write data, read it and compare the results. |

The image digest is a SHA256 identity for the image content.
It prevents a later change to the latest tag from changing this lab silently.
The CLI installer pins version 1.4.0 and checks the official Windows archive checksum.
The CLI and emulator have different version numbers. They are separate programs.

## Save the token on each Windows laptop

Copy your developer token from the LocalStack account page.
Run this command in Windows PowerShell. Paste the token only at the hidden prompt.

```powershell
# Keep credentials outside the repository and OneDrive.
$tokenFolder = Join-Path $env:LOCALAPPDATA 'hands-on-learning\localstack'
# Create the local credential folder if required.
New-Item -ItemType Directory -Path $tokenFolder -Force | Out-Null
# Read hidden input. Windows encrypts the saved SecureString for this user and computer.
Read-Host 'Paste LocalStack developer token' -AsSecureString |
    Export-Clixml -LiteralPath (Join-Path $tokenFolder 'auth-token.clixml')
```

Do not copy the token into code or commit the encrypted file.
The startup script temporarily passes the decrypted value to Docker Compose.
Docker retains the activation token in the container environment while the container exists.
Anyone with access to this Docker engine can inspect that environment. Avoid sharing unfiltered container inspection output.
The helper restores the previous PowerShell process value after startup.

## Predict, run and observe

Predict what a successful storage test must prove before you run it.
An open gateway alone does not prove that a record was stored correctly.

```mermaid
flowchart LR
    Script[Storage test] -->|Explicit local endpoint| Emulator[LocalStack]
    Emulator -->|Store bytes| S3[S3 object]
    Emulator -->|Store record| DB[DynamoDB item]
    S3 -->|Read bytes back| Compare[Compare expected and actual]
    DB -->|Read item back| Compare
    Compare -->|Both match| Pass[Storage checks pass]
```

The arrows show the test's request and response path.
The test uses dummy AWS credentials and a container-local endpoint.
The activation token enables the emulator. Dummy AWS credentials identify the emulated account.
No host AWS CLI is required for these checks.

Run the commands in README.md from this lab folder.
Expected success messages include PASS for S3 and PASS for DynamoDB.
The fixtures remain for inspection. Repeated verification replaces only the named learning object and record.
Do not change those names to application data unless you intend to replace those values.

## Persistence and recovery

The user selected AWS Hobby. PERSISTENCE is explicitly zero for this setup.
Automatic snapshot persistence is currently documented for Base and Ultimate.
Do not assume that records survive an emulator restart.
Run verify-storage.ps1 again to recreate the learning fixtures.
Later, Terraform and application seed scripts can recreate the full lab resources and sample data.

If startup fails, check Docker is running and the encrypted token exists for this Windows user.
If port 4566 is busy, identify the existing process before starting another emulator.
If storage verification fails, read the returned API error and check service readiness.
The first test used system Python, which lacked boto3. The corrected script uses the image's Python environment.

## Current handover

Observed on 2026-10-11: emulator version 2026.9.1:f6d6999e, running through Compose on loopback port 4566.
The user confirmed the token was saved locally. The startup helper decrypted it without displaying it.
S3 bucket creation, object write and object read passed.
DynamoDB table creation, record write and record read passed.
The official Windows CLI 1.4.0 was installed and reported its version.
SQS is configured and available. No queue processing exercise has run.
No full application or Minikube-to-LocalStack integration has been deployed.
Resume the Terraform Teacher lesson. Learner checkpoints remain pending.

## Sources

- [LocalStack token types and authentication](https://docs.localstack.cloud/aws/getting-started/auth-token/)
- [GitHub repository secret API](https://docs.github.com/en/rest/actions/secrets#get-a-repository-secret)
- [Use secrets in Actions workflows](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets)
- [Windows encrypted CLIXML limitations](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/export-clixml?view=powershell-7.5)
- [LocalStack persistence](https://docs.localstack.cloud/aws/developer-tools/snapshots/persistence/)
- [Official CLI installation and endpoint selection](https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/)
- [Official CLI release 1.4.0](https://github.com/localstack/lstk/releases/tag/v1.4.0)

## Selected placement follow-up (2026-10-11)

The user selected keeping LocalStack outside Minikube throughout this application course. Application workloads and later Argo CD/Istio run inside the cluster. Read [Application Architecture Teacher](<../../Goal/Application Architecture Teacher.md>) for the complete technology table, connections and network boundary. [Task 013](../../tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md) records this decision. The current host loopback endpoint is verified for laptop access only; a Pod-reachable route must be selected and tested before application integration.

## Pause and resume the lab

The order-processing-storage-localstack-1 container runs LocalStack.
The order application containers have not been created yet.
Stop the two lab components when you finish a session.

Run these commands in Windows PowerShell:

```powershell
# Stop the existing Minikube profile. Keep the cluster for the next session.
minikube stop --profile=minikube
# Stop only the LocalStack container from this lab.
docker --context desktop-linux stop order-processing-storage-localstack-1
```

Stop pauses these components. It does not delete the cluster or the repository.
Do not use minikube delete or docker compose down for this pause procedure.
LocalStack persistence is disabled. Treat the sample storage contents as temporary.
Stopping Minikube is different from destroying the Terraform sandbox resources.
Minikube keeps its local profile for restart. Recheck workload health when resuming.

When you return, start Minikube from Windows PowerShell:

```powershell
# Restart the existing cluster. Do not create a differently named profile.
minikube start --profile=minikube
# Confirm cluster readiness before running the next lesson.
minikube status --profile=minikube
```

Then run these commands from labs/localstack in this repository:

```powershell
# Reload the protected local token and start the existing storage lab.
& ./start-localstack.ps1
# Recreate the named sample fixtures and verify storage readback.
& ./verify-storage.ps1
```

The helper scripts default to Docker context desktop-linux.
Resume the Terraform Teacher Sections 1-4 and the configuration/live-object/state explanation.
The application architecture decision is recorded in Task 013.
These are user instructions. Adding them is not evidence that stop or restart was executed.
