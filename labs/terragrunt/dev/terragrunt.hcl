# Dev adopts the existing Terraform root and its existing state file.
# Do not change the prefix: the current resources already use these names.
include "root" {
  # Read the common source, backend arguments, and inputs from root.hcl.
  path = find_in_parent_folders("root.hcl")
}

# Pass the existing prefix to the Terraform root variable of the same name.
inputs = {
  resource_prefix = "order-processing-lab-tf"
}
