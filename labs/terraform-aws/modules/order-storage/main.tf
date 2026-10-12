# Provision three AWS-style resources through the provider supplied by the root.
# LocalStack provides these APIs outside Minikube in the current exercise.
resource "aws_s3_bucket" "artifacts" {
  # Interpolate the shared prefix and append a suffix for receipt-file storage.
  bucket = "${var.resource_prefix}-artifacts"
  # Refuse to delete a nonempty bucket. Verification removes only its own sample object.
  # Delete application data deliberately before a later destroy; do not force-delete unrelated data.
  force_destroy = false
  # Apply the descriptive tags supplied by the caller.
  tags = var.tags
} # End the bucket resource.

resource "aws_dynamodb_table" "orders" {
  # Append the orders suffix to the same shared prefix.
  name = "${var.resource_prefix}-orders"
  # Select on-demand capacity. This is an emulated setting, not a real AWS charge.
  billing_mode = "PAY_PER_REQUEST"
  # Every item is identified by its order_id partition-key value.
  hash_key = "order_id"
  # Declare only the key attribute's schema; ordinary item fields need no schema here.
  attribute {
    # Match the partition-key name above.
    name = "order_id"
    # S means a text/string key.
    type = "S"
  } # End the key schema attribute.
  # Apply the caller's descriptive labels.
  tags = var.tags
} # End the table resource.

resource "aws_sqs_queue" "jobs" {
  # Append the jobs suffix. This is a standard queue, not a FIFO queue.
  name = "${var.resource_prefix}-jobs"
  # Hide received messages for the caller's number of seconds.
  visibility_timeout_seconds = var.queue_visibility_seconds
  # Retain an unprocessed message for one day, or 86400 seconds.
  message_retention_seconds = 86400
  # Apply the caller's descriptive labels.
  tags = var.tags
} # End the queue resource. No artificial dependency joins these independent resources.
