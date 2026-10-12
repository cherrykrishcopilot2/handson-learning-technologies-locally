provider "kubernetes" {
  config_path    = pathexpand(var.kubeconfig_path)
  config_context = "minikube"
}

resource "kubernetes_namespace_v1" "lab" {
  metadata {
    name = "platform-iac-lab"
    labels = {
      "managed-by"     = "terraform"
      "learning-stage" = "stage1"
      "exercise"       = "baseline"
    }
  }
}
