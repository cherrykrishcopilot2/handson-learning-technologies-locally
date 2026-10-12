# Select the Terraform executable and AWS provider used by this root configuration.
# A provider is the plugin that sends resource requests to the selected API.
terraform {
  # Use the same installed executable as the Terraform foundation lab.
  required_version = "= 1.16.5"
  # Declare the plugin requirement. This block does not select an AWS endpoint.
  required_providers {
    # aws is the local provider name used by this configuration and its module.
    aws = {
      # Select the official HashiCorp AWS provider package.
      source = "hashicorp/aws"
      # Pin the exact version checked in the official registry on 2026-10-12.
      version = "= 6.68.0"
    } # End the AWS plugin requirement.
  }   # End required providers.
}     # End Terraform settings.
