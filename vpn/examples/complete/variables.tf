variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "vpc_id" { type = string }
variable "customer_public_ip" { type = string }
variable "pre_share_key" {
  type      = string
  sensitive = true
}
variable "local_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "remote_cidrs" {
  type    = list(string)
  default = ["192.168.0.0/16"]
}
