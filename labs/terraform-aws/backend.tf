# Store this root configuration's state beside the root source files.
# State maps Terraform addresses to the resources that this configuration manages.
terraform {
  # A local backend saves state on the laptop, rather than in S3.
  backend "local" {
    # This path is relative to this root directory during the Terraform exercise.
    # Git ignores this file. Keep it when later wrapping the module with Terragrunt.
    # The later wrapper must point to this existing absolute state path outside its cache.
    path = "terraform.tfstate"
  } # End local backend settings.
}   # End backend declaration.
