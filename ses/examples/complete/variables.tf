variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "email_identity" { type = string }
variable "email_address" { type = string }
variable "smtp_password" {
  type      = string
  sensitive = true
  default   = null
}
