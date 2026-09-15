variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "client_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
