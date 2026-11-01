# Share the Terraform source and backend setup across the three environments.
# A Terragrunt unit is one directory that calls one Terraform root configuration.
locals {
  # Read the name of the current unit directory: dev, staging, or prod.
  environment = basename(get_terragrunt_dir())

  # Dev uses the existing Terraform state. Keep its resources and addresses.
  # Staging and prod use separate state files in their own unit directories.
  state_path = local.environment == "dev" ? abspath("${get_terragrunt_dir()}/../../terraform-aws/terraform.tfstate") : abspath("${get_terragrunt_dir()}/terraform.tfstate")
}

# Tell Terragrunt which Terraform configuration to run.
terraform {
  # Use the existing root, not its child module. This preserves module addresses.
  source = "${get_terragrunt_dir()}/../../terraform-aws"

  # Supply an absolute state path during Terraform initialization.
  # The working copy can be in a cache, so a relative state path is unsafe here.
  extra_arguments "local_backend" {
    # Apply this argument only to Terraform init.
    commands = ["init"]
    # Override backend.tf's relative path with this environment's state file.
    arguments = ["-backend-config=path=${local.state_path}"]
  }
}

# Set the common queue visibility timeout to 30 seconds.
# A child unit can override this input if a later exercise requires it.
inputs = {
  queue_visibility_seconds = 30
}
