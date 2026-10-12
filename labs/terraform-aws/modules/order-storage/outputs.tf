# Return actual provider results so callers do not repeat resource naming rules.
output "bucket_name" {
  # Explain which module result this output provides.
  description = "S3 artifacts bucket name."
  # Read the configured/provider-recorded bucket name.
  value = aws_s3_bucket.artifacts.bucket
} # End the bucket result.

output "table_name" {
  # Explain the table result.
  description = "DynamoDB orders table name."
  # Read the managed table name.
  value = aws_dynamodb_table.orders.name
} # End the table result.

output "queue_url" {
  # Explain that clients use a URL for SQS requests.
  description = "SQS queue URL returned by LocalStack."
  # The provider's id for this resource is its queue URL.
  value = aws_sqs_queue.jobs.id
} # End the queue URL result.

output "queue_arn" {
  # Explain the resource identity rather than its API address.
  description = "SQS jobs queue Amazon Resource Name."
  # Read the ARN returned by the provider.
  value = aws_sqs_queue.jobs.arn
} # End the queue identity result.
