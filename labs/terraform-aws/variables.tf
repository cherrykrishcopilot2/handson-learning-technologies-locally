# Declare root inputs. Defaults select only the existing local emulator.
variable "localstack_endpoint" {
  # Explain the address that each provider service endpoint will use.
  description = "LocalStack gateway on this laptop. This lab accepts only the explicit loopback endpoint."
  # An endpoint is a text address used by an API client.
  type = string
  # Docker publishes this port on the laptop's loopback interface.
  default = "http://127.0.0.1:4566"
  # Reject another endpoint before planning resource operations.
  validation {
    # The exercise has one permitted gateway. Do not repurpose this lab for real AWS.
    condition = var.localstack_endpoint == "http://127.0.0.1:4566"
    # Explain an invalid input without displaying credentials.
    error_message = "Use the local lab gateway http://127.0.0.1:4566."
  } # End endpoint validation.
}   # End endpoint input.

variable "resource_prefix" {
  # A prefix groups related names. It is separate from the earlier smoke-test fixtures.
  description = "Prefix for the three Terraform-owned Order Processing Lab resources."
  # Names are strings, or text values.
  type = string
  # The module appends artifacts, orders and jobs to this prefix.
  default = "order-processing-lab-tf"
  # Permit the lab prefix and an optional simple environment suffix for later lessons.
  validation {
    # can returns false if the regular expression does not match the supplied name.
    condition = can(regex("^order-processing-lab-tf(-[a-z0-9]{1,12})?$", var.resource_prefix))
    # Restrict names to this lab and lowercase letters/digits for the optional suffix.
    error_message = "Use order-processing-lab-tf, optionally followed by a short lowercase environment suffix."
  } # End prefix validation.
}   # End prefix input.

variable "queue_visibility_seconds" {
  # Visibility is the time a received message is hidden from other consumers.
  description = "Seconds that a received SQS message stays hidden before it can be received again."
  # A number supplies a count of seconds, not text.
  type = number
  # Use 30 seconds in the normal exercise and the controlled drift repair.
  default = 30
  # AWS SQS permits integer values from zero to twelve hours for this setting.
  validation {
    # Reject negative values, values above 43200 seconds, and fractional seconds.
    condition = var.queue_visibility_seconds >= 0 && var.queue_visibility_seconds <= 43200 && floor(var.queue_visibility_seconds) == var.queue_visibility_seconds
    # Report the permitted units and range.
    error_message = "Supply whole seconds from 0 through 43200."
  } # End visibility validation.
}   # End queue visibility input.
