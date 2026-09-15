output "instance_id" {
  description = "ES instance ID"
  value       = tencentcloud_elasticsearch_instance.this.id
}

output "elasticsearch_vip" {
  description = "ES VIP"
  value       = tencentcloud_elasticsearch_instance.this.elasticsearch_vip
}

output "elasticsearch_port" {
  description = "ES port"
  value       = tencentcloud_elasticsearch_instance.this.elasticsearch_port
}

output "kibana_url" {
  description = "Kibana URL"
  value       = try(tencentcloud_elasticsearch_instance.this.kibana_url, null)
}
