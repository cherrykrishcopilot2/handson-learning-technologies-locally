# This file declares values that Terraform can display after an apply.
# An output reads a value. It does not create another Kubernetes object.

# Declare an output named "namespace_name".
output "namespace_name" {
  # Supply help text for this output.
  description = "The namespace managed by this exercise."

  # Read the name from the namespace resource.
  # metadata is a list in this provider's resource structure.
  # [0] selects its first item. List positions start at zero.
  value = kubernetes_namespace_v1.lab.metadata[0].name
} # End the namespace name output.

# Declare an output named "namespace_uid".
output "namespace_uid" {
  # Supply help text for this output.
  description = "Server-assigned identity of this namespace."

  # Read the unique identifier that Kubernetes assigns to the namespace.
  # A repair that preserves this identifier did not replace the namespace.
  value = kubernetes_namespace_v1.lab.metadata[0].uid
} # End the namespace identifier output.

# Declare an output named "cluster_context".
output "cluster_context" {
  # Supply help text for this output.
  description = "Explicit kubecontext configured for this exercise."

  # Display the same context name that main.tf uses.
  # This text reports the setting. It does not select or verify the cluster.
  value = "minikube"
} # End the context name output.
