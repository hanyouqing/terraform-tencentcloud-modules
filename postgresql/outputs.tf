output "instance_id" {
  description = "PostgreSQL instance ID"
  value       = tencentcloud_postgresql_instance.this.id
}

output "private_access_ip" {
  description = "Private IP"
  value       = try(tencentcloud_postgresql_instance.this.private_access_ip, null)
}

output "private_access_port" {
  description = "Private port"
  value       = try(tencentcloud_postgresql_instance.this.private_access_port, null)
}
