output "instance_id" {
  description = "Redis instance ID"
  value       = tencentcloud_redis_instance.this.id
}

output "ip" {
  description = "Redis private IP"
  value       = tencentcloud_redis_instance.this.ip
}

output "port" {
  description = "Redis port"
  value       = tencentcloud_redis_instance.this.port
}

output "status" {
  description = "Instance status"
  value       = tencentcloud_redis_instance.this.status
}
