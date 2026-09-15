variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "deploy_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "vpc_cidr_block" { type = string }
variable "cidr_block" { type = string }
