output "aks_ids" {
  description = "AKS cluster IDs keyed by the input map keys."
  value       = { for key, cluster in azurerm_kubernetes_cluster.aks : key => cluster.id }
}

output "aks_kubelet_identity_object_ids" {
  description = "AKS kubelet identity object IDs keyed by the input map keys."
  value       = { for key, cluster in azurerm_kubernetes_cluster.aks : key => cluster.kubelet_identity[0].object_id }
}
