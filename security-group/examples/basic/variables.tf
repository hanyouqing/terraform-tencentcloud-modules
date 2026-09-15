variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR allowed for SSH (do not use 0.0.0.0/0 in production)"
}
