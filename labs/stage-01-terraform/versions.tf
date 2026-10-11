# This file selects the Terraform executable version and the Kubernetes provider version.
# A provider is a plugin that sends requests to an external system.
# Terraform reads all .tf files in this directory as one configuration.

# Start the settings block for Terraform itself.
terraform {
  # The equals sign permits only Terraform 1.16.5.
  # Terraform stops if the executable has a different version.
  required_version = "= 1.16.5"

  # Start the list of providers that this configuration requires.
  required_providers {
    # Use "kubernetes" as the local name for this provider.
    kubernetes = {
      # Download the provider published by HashiCorp in the Terraform Registry.
      # This value identifies the provider package. It does not select a cluster.
      source = "hashicorp/kubernetes"

      # Permit only provider version 3.3.0.
      # The provider version is separate from the Terraform executable version.
      version = "= 3.3.0"
    } # End the settings for the Kubernetes provider.
  }   # End the list of required providers.
}     # End the Terraform settings block.
