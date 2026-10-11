# LocalStack storage lab

Start with [LocalStack Teacher](<LocalStack Teacher.md>).
This lab runs AWS service emulation in Docker outside Minikube.
It uses AWS Hobby configuration with automatic persistence disabled.

From this folder, in Windows PowerShell:

```powershell
# Install the checksum-verified Windows x64 CLI once on each laptop.
& ./install-lstk.ps1
# Load your locally saved token and start the pinned Docker image.
& ./start-localstack.ps1
# Verify S3 object storage and DynamoDB record storage using local endpoints.
& ./verify-storage.ps1
```

The gateway is http://127.0.0.1:4566.
The scripts default to the Docker context desktop-linux.
Pass -DockerContext with another context name if required on another laptop.
The startup script uses a Windows-encrypted credential. Linux and macOS require a local authentication variant.
The official lstk CLI is an additional interface. These scripts use Docker directly.
Do not use lstk start alongside this Compose lab: both could try to publish port 4566.

Open a new terminal after CLI installation. Inspect the existing emulator with:

```powershell
# Select the Compose-managed emulator. Do not start a second container.
lstk --endpoint-url http://127.0.0.1:4566 --non-interactive status
```

Sample names: order-processing-lab-artifacts and order-processing-lab-orders.
Verification leaves one object and one record for inspection.
Run verification again after restarting the emulator to recreate its fixtures.
The image is pinned by digest. The CLI version is recorded in the task evidence.

## Pause and resume

Stop the existing Minikube profile with minikube stop --profile=minikube. Stop the emulator with docker --context desktop-linux stop order-processing-storage-localstack-1. Read [LocalStack Teacher](<LocalStack Teacher.md>) for the complete restart procedure and temporary storage behavior. These instructions were documented; stop and restart were not executed by this documentation change.
