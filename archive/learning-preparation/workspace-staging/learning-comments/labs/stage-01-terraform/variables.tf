# This file declares an input value for the configuration.
# An input variable lets you supply a value without changing the resource code.

# Declare an input variable named "kubeconfig_path".
variable "kubeconfig_path" {
  # Supply help text that describes this variable.
  # This text does not configure the provider or copy the kubeconfig file.
  description = "Local kubeconfig containing the existing minikube context. Never commit the kubeconfig itself."

  # Accept a text value, called a string.
  type = string

  # Use this path when no other value is supplied.
  # "~" refers to the current user's home directory after pathexpand processes it.
  # main.tf selects the "minikube" context inside this file.
  default = "~/.kube/config"
} # End the input variable.
