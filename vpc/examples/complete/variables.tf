variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zones" {
  type        = list(string)
  description = "Two AZs for multi-AZ subnets"
  default     = ["ap-guangzhou-3", "ap-guangzhou-4"]
}
