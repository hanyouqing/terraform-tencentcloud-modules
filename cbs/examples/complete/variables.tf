variable "region" {
  type        = string
  description = "Tencent Cloud region"
  default     = "ap-guangzhou"
}

variable "availability_zone" {
  type    = string
  default = "ap-guangzhou-3"
}
variable "instance_id" {
  type        = string
  description = "CVM instance to attach the disk to"
  default     = null
}
