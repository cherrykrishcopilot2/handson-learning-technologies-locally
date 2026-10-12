# Expose module results at the root so they can be inspected and used by later stages.
output "resource_prefix" {
  # State which resources the verification helper must inspect.
  description = "Prefix of this Terraform-owned resource set."
  # Return the selected root input. This output creates no API resource.
  value = var.resource_prefix
} # End the prefix output.

output "localstack_endpoint" {
  # Explain the host-side API address; it is not a future Pod address.
  description = "Host-side LocalStack gateway used by Terraform."
  # Return the explicit local endpoint input.
  value = var.localstack_endpoint
} # End the endpoint output.

output "bucket_name" {
  # Identify where a future worker can store receipt objects.
  description = "Name of the S3 artifacts bucket."
  # Read the child module's output rather than duplicating its naming expression.
  value = module.order_storage.bucket_name
} # End the bucket output.

output "table_name" {
  # Identify where a future API can store order records.
  description = "Name of the DynamoDB orders table."
  # Read the child module's actual table name.
  value = module.order_storage.table_name
} # End the table output.

output "queue_url" {
  # SQS operations identify their destination using a queue URL.
  description = "LocalStack-generated URL for the SQS jobs queue."
  # Read the queue URL returned by the provider through the child module.
  value = module.order_storage.queue_url
} # End the queue URL output.

output "queue_arn" {
  # ARN means Amazon Resource Name. It identifies an emulated AWS resource.
  description = "ARN of the LocalStack SQS jobs queue."
  # Read the ARN from the module. An ARN does not mean the resource exists in real AWS.
  value = module.order_storage.queue_arn
} # End the queue ARN output.
