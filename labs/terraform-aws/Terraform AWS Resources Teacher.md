# Terraform AWS Resources Teacher: LocalStack

Date: 2026-10-12. Project: Order Processing Lab.
Read this lesson continuously. Codex does not ask quiz questions between its teaching steps.
Use the exact pushed topic commits supplied at delivery for a separate ChatGPT review.
This lesson's command results are expectations unless explicitly recorded as observed in [Task 019](../../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md).

## 1. Where to start and why this matters

The earlier lab used the Kubernetes provider to create one namespace.
This lab uses the AWS provider to create a bucket, table, and queue.
The init, plan, apply, state, drift, and destroy ideas remain the same.
The provider, target API, and resource types change.

Terraform runs on the laptop. It calls LocalStack on `http://127.0.0.1:4566`.
LocalStack runs in its existing Docker container outside Minikube.
The bucket, table, and queue are emulated resources, not three extra containers or Kubernetes Pods.
The later application runs inside Minikube and calls those services through an appropriate endpoint.
That Pod-to-emulator connection has not been implemented in this slice.

| Term | Meaning here |
| --- | --- |
| API | Application programming interface. A client sends service requests through it. |
| Endpoint | Address of the API client destination. The host address here is loopback port 4566. |
| Provider | Terraform's AWS plugin. Its service endpoints are explicitly redirected to LocalStack. |
| Module | A directory of Terraform configuration with inputs and outputs. |
| Root module | The working configuration directory that selects provider settings and backend. |
| Child module | `modules/order-storage`; it defines the three resource types. |
| Backend | The mechanism used to store Terraform state. This lesson uses a local file. |
| State | Stored mapping from Terraform resource addresses to managed API objects and attributes. |
| Fixture | Temporary sample data used to verify service behavior. |
| ARN | Amazon Resource Name. LocalStack returns ARN-shaped identifiers for its emulated resources. |

## 2. The configured connection path

```mermaid
flowchart LR
  R["Laptop: root Terraform configuration"] --> T["Terraform + AWS provider"]
  M["Child module: three resources"] --> T
  S["Local state outside caches"] <--> T
  T -->|"Local API requests, port 4566"| L
  subgraph D["External Docker container: LocalStack"]
    L["LocalStack API gateway"] --> B["S3 artifacts bucket"]
    L --> Q["SQS jobs queue"]
    L --> DB["DynamoDB orders table"]
  end
```

Arrows into Terraform supply configuration and stored state.
The gateway arrow represents service requests to the local emulator.
The container contains one emulator process environment with several service APIs.
This is the configured path, not proof of a fresh successful deployment.

## 3. What the three resources provide

S3 stores objects: a key identifies file content inside a bucket.
Our future worker can write a receipt file after processing an order.
Terraform creates the bucket. Application code writes the receipt; these are different responsibilities.

DynamoDB stores items in a table.
This table uses a text partition key named `order_id`.
The key identifies an order record. Ordinary fields such as status do not need separate table-schema declarations.
`PAY_PER_REQUEST` selects on-demand capacity in the emulated configuration; no real AWS table charge occurs here.

SQS stores messages for a consumer to receive.
A future worker receives an order-processing job and deletes it after successful processing.
This standard queue can deliver messages more than once. A later worker must handle repeats safely.
Visibility timeout is the period that a received message is hidden from other receivers.
It does not delete the message. The configured default is 30 seconds.
Retention is the maximum storage period for an unprocessed message; this queue uses one day.

The three resources are independent. Terraform may create them in parallel.
The module has no invented dependency just to force a teaching order.
We read and explain S3, DynamoDB, then SQS even when runtime operations overlap.

## 4. Guided file reading

Read the files in this order. Terraform merges them as configuration; filename order does not control resource execution.

| File | What to follow |
| --- | --- |
| `versions.tf` | Exact executable/provider versions; keep the generated provider lock file. |
| `variables.tf` | Permitted local endpoint, resource prefix, and queue visibility seconds. |
| `provider.tf` | Dummy credentials, fixed region, skipped real-cloud initialization checks, explicit service endpoints. |
| `backend.tf` | State stored beside this root, outside provider or future Terragrunt caches. |
| `main.tf` | Source directory and inputs supplied to the `order_storage` module. |
| `modules/order-storage/variables.tf` | Required module inputs and their types. |
| `modules/order-storage/main.tf` | Bucket, table/key schema, queue settings, and descriptive tags. |
| Module/root `outputs.tf` | Actual resource names, queue URL/ARN, prefix, and host-side endpoint. |
| `verify-resources.ps1` and `.py` | Independent API checks, temporary fixtures, controlled drift, and cleanup boundaries. |
| `inspect-generated-files.ps1` | Readable views that preserve the original plans and state. |

The full queue resource address is `module.order_storage.aws_sqs_queue.jobs`.
`order_storage` identifies the module call; `aws_sqs_queue` identifies the type; `jobs` is its local resource name.
The real queue name is `order-processing-lab-tf-jobs` with default inputs.
Terraform's address and the API resource name have different purposes.

## 5. Local credentials and endpoint scope

Terraform uses `test` as a dummy access key, secret, and session token.
These values select the local test account; they are not real AWS credentials.
LocalStack's activation token is a separate credential loaded only by the existing startup script.
The Terraform source never reads that activation token.

The root validates the endpoint against `http://127.0.0.1:4566`.
S3, DynamoDB, SQS, and STS provider endpoints all use it.
STS is the Security Token Service; its endpoint remains local even though initialization credential/account checks are skipped.
Path-style S3 addressing puts the bucket name in the URL path and works with this numeric loopback address.
These rules apply to this root configuration. Do not repurpose it for a real AWS account.

Terraform state stays on the laptop. The artifacts bucket does not store this lab's Terraform state.
Keep the backend separate from the emulator because its data is intentionally temporary.
State and saved plans remain excluded from Git; their readable copies can also contain sensitive information.

## 6. Create, inspect, and use resources

Start the existing external LocalStack container if it is stopped.
Do not start a second container on the same port.
Then use the [README command reference](README.md) from this directory.

Init downloads/configures the pinned provider and discovers the child module. It creates no service resource.
Formatting and validation check source structure; they do not demonstrate a working service connection.
Absence verification confirms the three dedicated names are unused before the first apply.
The expected empty-state plan has three additions and no updates or deletions.
Read the saved plan and its prepared view before apply.

Apply creates the resources through LocalStack and records them in the local state.
Outputs expose actual names and the provider-returned queue URL.
State list should show three addresses under `module.order_storage`.
A normal plan after successful convergence should show no resource changes.

The smoke helper proves more than resource existence:

1. Write an S3 object and compare the returned bytes.
2. Write a DynamoDB item and compare a consistent read.
3. Send, receive, and delete an SQS message.
4. Remove only the helper's temporary S3 object and DynamoDB item.

The helper leaves infrastructure provisioned. It does not change Terraform ownership.
An application database record is not a resource record in Terraform state.

## 7. Teach drift with one queue setting

The desired queue visibility remains 30 seconds in configuration.
The helper's drift mode changes the live setting to 60 seconds through the SQS API.
Terraform does not watch and repair this setting continuously.
The next normal plan should propose one in-place queue update from 60 back to 30.
Keep configuration unchanged when restoring the original desired value.

```powershell
# Use the Terraform executable variable prepared in the README.
# Change only the lab queue's live visibility setting outside Terraform.
& ./verify-resources.ps1 -Mode drift
# Save the proposed repair; this command does not change the queue.
& $tf plan '-out=repair.tfplan'
# Prepare readable repair-plan and current-state views.
& ./inspect-generated-files.ps1
# Display the saved operations before performing them.
& $tf show repair.tfplan
# Restore the queue setting by applying the reviewed repair plan.
& $tf apply repair.tfplan
# Refresh the state views after successful repair.
& ./inspect-generated-files.ps1
# Inspect the actual APIs and expect queue visibility of 30 seconds.
& ./verify-resources.ps1 -Mode inspect
```

If you instead want 60 seconds, change the root input and review a new plan.
That is a new desired configuration rather than repair of unwanted drift.
An in-place update preserves the queue. A replacement would destroy and recreate a resource.

## 8. Cleanup and recreate

Destroy affects this root's managed bucket, table, and queue.
It does not stop LocalStack, delete Minikube, or remove the earlier smoke-test resource names.
Deleting the table or queue deletes their data. Keep application data out of this lifecycle exercise.
The S3 resource refuses to destroy a nonempty bucket because `force_destroy` is false.
The verification helper removes its own sample object; remove any other lab data deliberately before cleanup.

```powershell
# Save deletion operations for this configuration's managed resources.
& $tf plan -destroy '-out=destroy.tfplan'
# Prepare readable copies before deletion.
& ./inspect-generated-files.ps1
# Read the saved deletion operations.
& $tf show destroy.tfplan
# Delete only the resources identified in that reviewed plan.
& $tf apply destroy.tfplan
# Refresh state views after deletion.
& ./inspect-generated-files.ps1
# Verify that these exact three resource names are absent through the service APIs.
& ./verify-resources.ps1 -Mode absent
# Save a new creation plan from the same configuration and empty managed-resource state.
& $tf plan '-out=recreate.tfplan'
# Refresh readable plans and state without modifying their originals.
& ./inspect-generated-files.ps1
# Inspect the new creation plan before applying it.
& $tf show recreate.tfplan
# Recreate the three resources for the later Terragrunt transition.
& $tf apply recreate.tfplan
# Refresh the final state views before handing over the lab.
& ./inspect-generated-files.ps1
```

Source configuration remains after destroy. It still declares the resources, so another normal plan proposes creation.
Do not delete state to hide a difference or make an import unnecessary.

## 9. Failure recovery and temporary emulator data

| Symptom | Meaning to check | Recovery |
| --- | --- | --- |
| Local endpoint refuses connection | The existing emulator is stopped or not listening. | Start the existing Compose lab; check its health. |
| Initialization cannot download provider | Dependency network access failed. | Resolve access and retry init; do not change resource scope. |
| A dedicated resource already exists with empty state | Another configuration or previous incomplete run may own it. | Inspect ownership/state before creation or import. |
| Plan proposes a replacement instead of a label/setting update | A different resource field or identity changed. | Read the exact replacement reason before apply. |
| S3 deletion fails because the bucket has objects | force_destroy=false is protecting data. | Remove only intended lab data, then create a fresh reviewed destroy plan. |
| SQS smoke test finds existing messages | The dedicated queue is in use. | Inspect the consumer/test setup before receiving unrelated messages. |
| State lists objects after an emulator restart | Local state survived but emulator infrastructure/data may not have. | Read a fresh plan; recreate missing infrastructure; reseed application data separately. |

Persistence is disabled in the existing emulator configuration.
Terraform can recreate a lost bucket, table, and queue. It cannot recover lost receipt files, order items, or messages.

## 10. Why Terragrunt comes next

First understand and provision the resources with plain Terraform.
Then Terragrunt supplies shared inputs and organizes this same reusable module.
It does not replace the AWS provider or become another storage service.
Keep this root's state as the authoritative starting point during the transition.
The wrapper must use an explicit state path outside its disposable cache.
Its first plan should show no unintended resource changes.
Keep the root's `module.order_storage` call when wrapping this working configuration.
Pointing Terragrunt directly at the child would remove that address prefix and requires an explicit state migration.
Do not silently create duplicate resources by changing module addresses.
The wrapper has not been implemented in this Terraform slice.

## Review after teaching

Use ChatGPT for questions after reading the lesson, rather than interrupting the teaching session.
Review provider endpoints, inputs, module addresses, local state, create/read/update/delete, queue visibility, and the Terragrunt transition.
Supply the exact pushed topic commits and current lesson files from the delivery message.
The learner checkpoint still needs assessment and independent execution evidence.

## Observed runtime exercise, 2026-10-12

The assistant initialized AWS provider 6.68.0 using Terraform 1.16.5.
Creation added three resources. Functional S3, DynamoDB and SQS checks passed.
An external queue change to 60 seconds produced one in-place repair to 30 seconds.
Post-repair inspection and a no-change plan passed.
The explicit nonlocal-endpoint input was rejected by validation.
Cleanup deleted exactly the three dedicated resources; absence checks passed.
Recreation added the same three named resources. Functional checks passed again and the final plan had no changes.
Final state contains three managed resources and retains the same state lineage.
The resources remain provisioned for the later Terragrunt transition; Task 019 records the backend location and evidence.
These observed agent checks establish the lab behavior. They do not complete the learner assessment.

## Sources

- [LocalStack Terraform configuration](https://docs.localstack.cloud/aws/connecting/infrastructure-as-code/terraform/).
- [Pinned AWS provider documentation](https://registry.terraform.io/providers/hashicorp/aws/6.68.0/docs).
- [Terraform module composition](https://developer.hashicorp.com/terraform/language/modules).
- [Terraform local backend](https://developer.hashicorp.com/terraform/language/backend/local).
