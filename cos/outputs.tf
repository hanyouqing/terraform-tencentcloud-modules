output "bucket_ids" {
  description = "Map of COS bucket IDs"
  value       = { for k, v in tencentcloud_cos_bucket.this : k => v.id }
}

output "bucket_urls" {
  description = "Map of COS bucket URLs"
  value       = { for k, v in tencentcloud_cos_bucket.this : k => v.cos_bucket_url }
}
