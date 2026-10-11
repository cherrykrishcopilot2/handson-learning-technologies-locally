# TASK: 012 - LocalStack setup and portability

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.
Previous task: [Task 011](TASK-011-LEARNING-DIAGRAMS-AND-PROJECT-NAMES.md).
The user authorized early LocalStack storage setup and asks how to reproduce the lab on another laptop.
Standing commit and push permission applies to this learning repository.
The account token must remain outside Git and chat.

## Implementation

Repository: handson-learning-technologies-locally. Branch: main.
Verified base: e964db70e792bac1bac4a0be1996a17a8738ba95.
Added [LocalStack Teacher](<../labs/localstack/LocalStack Teacher.md>) to explain local credentials, GitHub Actions secrets, configuration portability and runtime data.
Recommended: versioned setup in Git, local developer authentication per laptop, and an Actions secret only for future CI tests.
No CI secret or workflow was created. No paid plan was selected.

## Execution

Observed: Docker Desktop Linux engine 29.8.2, Compose v5.5.1, existing Minikube container running.
Initial engine access was denied inside the sandbox. Approved access succeeded.
No LocalStack token was configured in the checked environment scopes and standard config locations at preparation time.
Provided a hidden-input Windows PowerShell command to save an encrypted token outside OneDrive and Git.
The user replied "ok"; this is not evidence of successful credential storage.
Observed: docker pull localstack/localstack:latest completed successfully.
Downloaded digest: sha256:0c644ede65c2d0c95737e09a39007828bd381bdb07ca8200c6bf17d66a4ed191.
The digest does not establish activation, service readiness, storage correctness or an installed application version.
Read official LocalStack, GitHub and Microsoft documentation. Reviewed the teacher lesson and task links.
No Kubernetes changes or storage resource creation occurred in this follow-up.
Documentation publication is recorded by the resulting Git commit and remote push output.

## Results

Status: portability explanation documented; installation partial, pending authentication and storage verification.
A Git clone copies configuration, not live Minikube or LocalStack data.
Windows encrypted CLIXML must be saved again under the user account on the second machine.
GitHub Actions secrets cannot be read back as credential values by a local client through the secret API.
Account plan and persistence eligibility remain unconfirmed.

### Handover

- Starting point: main, labs/localstack/LocalStack Teacher.md and this record. No installed storage service is claimed.
- Remaining work: confirm local token save and account plan; prepare digest-pinned startup configuration; start LocalStack; verify S3 and DynamoDB operations; document actual results.
- Acceptance: LocalStack activation and service readiness succeed, and harmless test data can be written and read through local endpoints. Second-laptop reproduction remains future work.
- Authorization/dependencies: installation and learning-repo push are authorized. Token entry remains a user action. Sandbox permissions still apply.
- Learning resume point: Terraform Teacher Sections 1-4 and the configuration/live-object/state understanding check. No learner checkpoint was completed by installation preparation.

Next task: Not assigned.

## Follow-up: activated storage setup and CLI installation

Date: 2026-10-11, Asia/Calcutta. User requested continuous task and teacher updates.
Starting revision for this follow-up: 6b6de1b (portability documentation pushed to main).
The earlier partial status above is historical. The current outcome follows.

### Understanding

User-provided evidence: AWS Hobby selected in the account screenshot; token reported saved locally.
The user also requested the CLI installation. Install the current lstk CLI, rather than the deprecated localstack CLI.
Automatic snapshot persistence remains disabled. No paid upgrade was requested.

### Implementation

Added commented compose.yaml, start-localstack.ps1, verify-storage.ps1, verify-storage.py, install-lstk.ps1 and a concise README under labs/localstack.
Expanded LocalStack Teacher.md with file reading order, hidden token entry, storage request diagram, recovery and actual execution results.
Compose selects the downloaded image digest, loopback 4566, S3/DynamoDB/SQS, two CPUs and a 1 GiB memory limit.
No Docker socket is mounted. Minikube is unchanged. PERSISTENCE=0 makes recreation explicit.
Windows startup reads the encrypted token and restores the previous process environment value after launching Compose.
Docker retains its activation token in the container environment. Do not publish unfiltered container inspection output.
Windows installer downloads the official x64 CLI 1.4.0 release and verifies SHA256 before extraction.
Archive checksum: 4328ce565080d0d94c9185caca51164983aae2d676c6266d79fe480a026f5fa8.
Installer adds its version folder to the current user's PATH. New terminal windows inherit it.

### Execution

Observed: sandbox LOCALAPPDATA differs from the normal Windows user location. Approved execution found the saved file in the real user location.
No token value was printed or stored in the repository.
PowerShell startup and verification scripts parsed successfully.
Compose config --quiet passed. The emulator started and its gateway became reachable.
First storage test failed with ModuleNotFoundError: boto3 because system Python lacked that dependency.
Inspection located /opt/code/localstack/.venv/bin/python. The script now uses this environment without installing extra Python packages.
Corrected test passed S3 bucket creation, object write and content readback.
Corrected test passed DynamoDB table creation, record write and consistent readback.
Learning fixtures: bucket order-processing-lab-artifacts, key learning/storage-check.txt, table order-processing-lab-orders and record learning-storage-check.
Emulator info reported version 2026.9.1:f6d6999e and is_license_activated=True.
Health reported S3 and DynamoDB running, SQS available. No SQS operations were tested.
Container order-processing-storage-localstack-1 was healthy and exposed only 127.0.0.1:4566.
Official CLI download checksum matched. lstk --version returned 1.4.0.
CLI installed at the Windows user's LocalAppData/Programs/LocalStack/1.4.0/lstk.exe.
lstk --endpoint-url http://127.0.0.1:4566 --non-interactive status confirmed the existing AWS emulator was running, version 2026.9.1.
The CLI also printed "No resources deployed". This does not overturn direct S3/DynamoDB API readback evidence; no CLI-managed application deployment was performed.
Git diff and PowerShell parse checks are the pre-commit checks. Actual commit and push results are recorded in Git history and the reported remote update.

### Results and handover

Current status: local storage installation, activation, CLI installation and S3/DynamoDB smoke checks complete.
Learning checkpoints, restart persistence tests, second-laptop installation and application integration remain unperformed.
The emulator remains running. Only harmless learning fixtures were created.
Start at labs/localstack/README.md and LocalStack Teacher.md for reproduction.
On another Windows x64 laptop, install the pinned CLI, save the token locally, start the pinned image and rerun the storage test.
Use the official platform-specific CLI installer and local authentication on Linux or macOS; these Windows helpers do not claim cross-platform execution.
Resume Terraform Teacher Sections 1-4 and its configuration/live-object/state understanding question.
No learner goal is complete merely because the agent installed software.

Sources: [CLI guide](https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/), [official release](https://github.com/localstack/lstk/releases/tag/v1.4.0), [persistence](https://docs.localstack.cloud/aws/developer-tools/snapshots/persistence/).

Next task: Not assigned.

Follow-up 2026-10-11: [Task 013](TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md) records the user's decision to retain external LocalStack and place application workloads inside Minikube. It updates the architecture and teaching route. Task 012's installation results remain historical evidence.

## Follow-up: pause and resume instructions (2026-10-11)

Understanding: the user asks whether the lab can be stopped while away and resumed later. The order-processing-storage container is the emulator, not a deployed order application.
Implementation: added explicit-profile Minikube stop/start commands and the specific Docker container stop command to LocalStack Teacher.md; linked the procedure from README.md. Restart reloads the protected token and reruns the storage checks to recreate temporary fixtures.
Execution: read the current repository state at 22af6856bfdd6cac40c057f02edc73084b505b32 and reviewed instructions against the previously recorded profile and container names. No stop or restart command was executed. Git diff checks are the documentation verification.
Results: pause/resume instructions documented. Existing activation/storage checks remain historical evidence. LocalStack persistence remains disabled. Learner checkpoints remain pending.
Handover: run the documented stop commands when ending the session; restart the same profile and emulator when returning, verify readiness, then resume Terraform Teacher Sections 1-4. User execution of this procedure is not yet observed.
Next task: Not assigned.
