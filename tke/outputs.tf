output "cluster_id" {
  description = "TKE cluster ID"
  value       = tencentcloud_kubernetes_cluster.this.id
}

output "cluster_name" {
  description = "TKE cluster name"
  value       = tencentcloud_kubernetes_cluster.this.cluster_name
}

output "kube_config" {
  description = "Kubeconfig (sensitive)"
  value       = tencentcloud_kubernetes_cluster.this.kube_config
  sensitive   = true
}

output "node_pool_id" {
  description = "Managed node pool ID"
  value       = try(tencentcloud_kubernetes_node_pool.this[0].id, null)
}
