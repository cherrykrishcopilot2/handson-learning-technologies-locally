# Staging has its own resource names and its own local state file.
# This file defines a possible environment. It does not create resources.
include "root" {
  # Read the common source, backend arguments, and inputs from root.hcl.
  path = find_in_parent_folders("root.hcl")
}

# The module appends artifacts, orders, and jobs to this prefix.
inputs = {
  resource_prefix = "order-processing-lab-tf-staging"
}
