variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
