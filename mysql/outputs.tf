output "instance_id" {
  description = "MySQL instance ID"
  value       = tencentcloud_mysql_instance.this.id
}

output "intranet_ip" {
  description = "Intranet IP"
  value       = tencentcloud_mysql_instance.this.intranet_ip
}

output "intranet_port" {
  description = "Intranet port"
  value       = tencentcloud_mysql_instance.this.intranet_port
}
