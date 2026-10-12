# Order Processing Lab: Terraform local AWS resources

Start with [Terraform AWS Resources Teacher.md](<Terraform AWS Resources Teacher.md>). Read continuously; review questions belong in ChatGPT afterward.
Terraform 1.16.5 and AWS provider 6.68.0 manage resources in the existing external LocalStack container.
The root configuration owns the local provider and state. `modules/order-storage` defines the reusable resources.

| Resource | Default name | Later application role |
| --- | --- | --- |
| S3 bucket | order-processing-lab-tf-artifacts | Receipt files. |
| DynamoDB table | order-processing-lab-tf-orders | Order records keyed by order_id. |
| SQS queue | order-processing-lab-tf-jobs | Jobs for a future worker. |

These names differ from earlier script-created fixtures. No real AWS credential is required.
LocalStack's protected activation token is used only by its startup script, not by Terraform.

## Command reference

Run from this directory in PowerShell. Startup belongs to [the existing LocalStack lab](../localstack/README.md).
Read the teacher before apply or cleanup. The code fixes the endpoint to loopback port 4566.

```powershell
# Store the path of the already installed Terraform executable.
$tf = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'
# Prepare this root configuration, backend, module, and pinned provider.
& $tf init
# Check formatting without rewriting files.
& $tf fmt -check -recursive
# Validate configuration structure; this does not prove API readiness.
& $tf validate
# Verify only the three expected lab resource names are absent before a first creation.
& ./verify-resources.ps1 -Mode absent
# Save proposed creation operations without applying them.
& $tf plan '-out=create.tfplan'
# Refresh readable copies without changing the original plan or state.
& ./inspect-generated-files.ps1
# Display the proposed creation operations before applying them.
& $tf show create.tfplan
# Create only the resources in the reviewed saved plan.
& $tf apply create.tfplan
# Refresh readable state after the successful apply.
& ./inspect-generated-files.ps1
# Write/read temporary storage fixtures and send/receive/delete a queue message.
# The helper cleans up its sample storage data; infrastructure remains provisioned.
& ./verify-resources.ps1 -Mode smoke
# Compare actual resources with the desired configuration; expect no resource changes.
& $tf plan
```

See the teacher for the queue drift/repair exercise, explicit cleanup, and recreation.
Use [the ChatGPT review guide](CHATGPT_REVIEW_GUIDE.md) after teaching. Its generated prompt receives actual pushed topic commits after approved publication.
Leave state beside this root for the later Terragrunt transition; do not copy it into a disposable cache.
Readable plans are in `Readable Files`; state views are in `Readable State Files`. Both are ignored by Git.
See [the generated-file guide](STATE_AND_PLAN_GUIDE.md) and [Task 019](../../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md).

LocalStack persistence is disabled. Terraform can recreate missing infrastructure after restart; it cannot recover deleted application data.
The frontend/API are still memory-only and are not yet connected to these resources.
