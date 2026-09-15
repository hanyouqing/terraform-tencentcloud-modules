variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "bundle_id" { type = string }
variable "blueprint_id" { type = string }
variable "zone" {
  type    = string
  default = "ap-guangzhou-3"
}
