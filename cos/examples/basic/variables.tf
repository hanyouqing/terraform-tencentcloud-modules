variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "app_id" {
  type        = string
  description = "Tencent Cloud APPID used in bucket naming"
}
