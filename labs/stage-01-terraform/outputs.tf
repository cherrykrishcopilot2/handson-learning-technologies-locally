output "namespace_name" {
  description = "The namespace managed by this exercise."
  value       = kubernetes_namespace_v1.lab.metadata[0].name
}

output "namespace_uid" {
  description = "Server-assigned identity of this namespace."
  value       = kubernetes_namespace_v1.lab.metadata[0].uid
}

output "cluster_context" {
  description = "Explicit kubecontext configured for this exercise."
  value       = "minikube"
}
