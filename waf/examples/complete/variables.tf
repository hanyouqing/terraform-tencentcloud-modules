variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "waf_instance_id" { type = string }
variable "domain" { type = string }
variable "origin_ips" { type = list(string) }
