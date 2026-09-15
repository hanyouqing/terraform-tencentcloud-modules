
output "data_engine_id" {
  description = "DLC data engine ID"
  value       = try(tencentcloud_dlc_data_engine.this.data_engine_id, tencentcloud_dlc_data_engine.this.id)
}

output "id" {
  description = "Resource ID"
  value       = tencentcloud_dlc_data_engine.this.id
}
