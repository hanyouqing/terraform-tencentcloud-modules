
output "cluster_id" {
  description = "EMR cluster ID"
  value       = tencentcloud_emr_cluster.this.id
}
