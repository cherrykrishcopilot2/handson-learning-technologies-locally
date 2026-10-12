# Describe the inputs supplied by the root Terraform configuration, then later by Terragrunt.
variable "resource_prefix" {
  # The caller chooses the shared resource-name prefix.
  description = "Name prefix for this module's bucket, table and queue."
  # Accept a text value. The root configuration validates the lab naming boundary.
  type = string
} # End the required prefix input; there is no module-level default.

variable "queue_visibility_seconds" {
  # Define the units and behavior of this SQS setting.
  description = "Whole seconds that a received queue message is hidden from other receivers."
  # Accept the root's numeric value.
  type = number
} # End the required visibility input.

variable "tags" {
  # The caller supplies shared descriptive labels.
  description = "Descriptive tags applied to all resources in this module."
  # A map associates each text key with a text value.
  type = map(string)
} # End the required tag input.
