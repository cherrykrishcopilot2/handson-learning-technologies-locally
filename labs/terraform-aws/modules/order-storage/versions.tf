# Declare this reusable module's provider requirement without configuring endpoints here.
terraform {
  # Match the tested Terraform executable used by the root exercise.
  required_version = "= 1.16.5"
  # The root supplies configuration for this provider.
  required_providers {
    # aws is the provider name used by the three resource types below.
    aws = {
      # Require the official AWS plugin.
      source = "hashicorp/aws"
      # Use the same exact tested provider version as the root.
      version = "= 6.68.0"
    } # End the module provider requirement.
  }   # End required providers.
}     # End module tool requirements.
