variable "kubeconfig_path" {
  description = "Local kubeconfig containing the existing minikube context. Never commit the kubeconfig itself."
  type        = string
  default     = "~/.kube/config"
}
