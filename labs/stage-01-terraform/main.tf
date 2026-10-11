# This file selects the cluster and declares one namespace.
# A namespace groups Kubernetes resources inside a cluster.
# This exercise uses a separate namespace to keep its resources together.

# Configure the provider with the local name "kubernetes".
provider "kubernetes" {
  # Read the kubeconfig path from the input variable.
  # pathexpand changes "~" to the current user's home directory.
  # The kubeconfig file contains connection details and references to credentials.
  config_path = pathexpand(var.kubeconfig_path)

  # Select the "minikube" context from that kubeconfig file.
  # A context selects a cluster, a user identity, and an optional default namespace.
  # This setting takes precedence over the kubeconfig's current context.
  config_context = "minikube"
} # End the provider configuration.

# Declare one namespace resource.
# "kubernetes_namespace_v1" is the resource type supplied by the provider.
# "lab" is Terraform's local resource name.
# The complete resource address is kubernetes_namespace_v1.lab.
resource "kubernetes_namespace_v1" "lab" {
  # Start the Kubernetes object's identifying information.
  metadata {
    # Set the actual namespace name in the cluster.
    # This name differs from Terraform's local resource name, "lab".
    # Deleting this namespace also deletes the resources inside it.
    name = "platform-iac-lab"

    # Start a map of label names and their text values.
    # Labels identify and group objects. These labels do not grant permissions.
    labels = {
      # Identify Terraform as the tool that manages this object.
      "managed-by" = "terraform"

      # Identify the learning stage that uses this namespace.
      "learning-stage" = "stage1"

      # Set the desired label value for the change-and-repair exercise.
      # A manual change to this label causes a difference from this configuration.
      # A normal Terraform plan proposes an update to restore "baseline".
      "exercise" = "baseline"
    } # End the label map.
  }   # End the object's identifying information.
}     # End the namespace resource.
