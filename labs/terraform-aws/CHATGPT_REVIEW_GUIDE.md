# ChatGPT review: Terraform local AWS resources

Implementation commit: `db1b92125bf8c095a7b33488640c6fb666b4c506`.
This commit contains the commented module, teaching lesson and verified lifecycle evidence.
The user approved publication. The implementation and delivery record were pushed to main.
[Task 019](../../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) records the successful push and remote revision check.
The generated prompt identifies the latest verified published revision, including the publication receipt.

After publication, the assistant prepares `Readable Files/ChatGPT Review Prompt.txt` with all actual pushed Terraform-topic commits.
That file is a generated review snapshot and stays outside Git with the other readable views.
It includes the chronological history and the exact latest published review revision, with no commit placeholder.
The source files and this guide remain tracked.

Read [Terraform AWS Resources Teacher](<Terraform AWS Resources Teacher.md>) continuously before the separate assessment.
Review these files at the identified published revision:

- `labs/terraform-aws/README.md` and `Terraform AWS Resources Teacher.md`.
- Root `versions.tf`, `provider.tf`, `variables.tf`, `backend.tf`, `main.tf`, and `outputs.tf`.
- All four HCL files in `labs/terraform-aws/modules/order-storage`.
- `verify-resources.ps1`, `verify-resources.py`, `inspect-generated-files.ps1`, and `STATE_AND_PLAN_GUIDE.md`.
- `tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md` and relevant goal records.

Tell ChatGPT to use simple English, ask one question at a time, and assess the following concepts:

1. AWS provider versus Kubernetes provider; explicit service endpoints and dummy credentials.
2. Root/child modules, inputs, outputs, Terraform addresses and actual resource names.
3. S3 objects, DynamoDB partition keys/items, SQS message visibility and deletion.
4. Configuration, live API results, local state, saved plans, and readable generated copies.
5. Creation, no-change plans, controlled drift, in-place repair, cleanup and recreation.
6. LocalStack data loss versus Terraform infrastructure recreation.
7. The later Terragrunt wrapper and why existing state/module addresses must be preserved.

Ask it to request the files if private-repository access is unavailable, rather than claim unseen content was reviewed.
Ask it to finish with demonstrated understanding, corrections and remaining practical work.
An earlier successful assistant run is not evidence that the learner independently repeated the exercise.
