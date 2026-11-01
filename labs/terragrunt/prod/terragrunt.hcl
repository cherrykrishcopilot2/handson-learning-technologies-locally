# Prod is a local learning environment with separate names and state.
# This file does not deploy resources or connect to a real AWS account.
include "root" {
  # Read the common source, backend arguments, and inputs from root.hcl.
  path = find_in_parent_folders("root.hcl")
}

# The module appends artifacts, orders, and jobs to this prefix.
inputs = {
  resource_prefix = "order-processing-lab-tf-prod"
}
