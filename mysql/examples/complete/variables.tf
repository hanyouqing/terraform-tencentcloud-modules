variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zone" { type = string }
variable "first_slave_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "root_password" {
  type      = string
  sensitive = true
}
