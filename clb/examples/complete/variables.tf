variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "backend_instance_id" {
  type    = string
  default = null
}
