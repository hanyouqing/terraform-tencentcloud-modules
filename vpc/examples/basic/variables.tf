variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone for subnets"
  default     = "ap-guangzhou-3"
}
