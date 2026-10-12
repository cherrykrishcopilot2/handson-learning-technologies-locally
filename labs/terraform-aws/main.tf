# Call a reusable resource module from the root configuration.
# A module groups resources behind inputs and outputs.
module "order_storage" {
  # Read module source from this repository, relative to this root directory.
  source = "./modules/order-storage"
  # Pass the root name prefix to the child module's input of the same name.
  resource_prefix = var.resource_prefix
  # Pass the queue setting in seconds. The child module uses it on the SQS resource.
  queue_visibility_seconds = var.queue_visibility_seconds
  # Tags are descriptive key/value labels. They do not grant access permissions.
  tags = {
    # Identify the generic course project.
    Project = "Order Processing Lab"
    # Identify the tool responsible for these resource settings.
    ManagedBy = "Terraform"
    # Distinguish this exercise from the Kubernetes namespace foundation.
    LearningStage = "terraform-aws"
  } # End the shared tags passed to all three resources.
}   # End the module call. The child inherits the root AWS provider.
