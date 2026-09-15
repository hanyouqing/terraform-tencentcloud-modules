variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "db_password" {
  type      = string
  sensitive = true
}
