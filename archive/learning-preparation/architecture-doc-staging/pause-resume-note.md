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
