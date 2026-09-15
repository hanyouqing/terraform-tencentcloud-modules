variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zone" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "security_groups" {
  type    = list(string)
  default = []
}
variable "password" {
  type      = string
  sensitive = true
}
variable "replica_zone_ids" {
  type    = list(number)
  default = []
}
