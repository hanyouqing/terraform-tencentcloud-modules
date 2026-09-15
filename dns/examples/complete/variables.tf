variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "private_domain" { type = string }
variable "vpc_id" { type = string }
variable "app_ip" { type = string }
