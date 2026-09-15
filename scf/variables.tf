
variable "functions" {
  type = map(object({
    name              = string
    handler           = string
    runtime           = string
    description       = optional(string, "Managed by Terraform")
    mem_size          = optional(number, 128)
    timeout           = optional(number, 3)
    namespace         = optional(string, "default")
    zip_file          = optional(string)
    cos_bucket_name   = optional(string)
    cos_object_name   = optional(string)
    cos_bucket_region = optional(string)
    vpc_id            = optional(string)
    subnet_id         = optional(string)
    enable_public_net = optional(bool, false)
    environment       = optional(map(string), {})
    tags              = optional(map(string), {})
  }))
  description = "Map of SCF functions (provide zip_file or COS location)"
  default     = {}
}

variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
