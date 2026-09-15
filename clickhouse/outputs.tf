
output "instance_id" {
  description = "ClickHouse instance ID"
  value       = tencentcloud_clickhouse_instance.this.id
}
