
variable "data_engine_name" {
  type        = string
  description = "Virtual cluster / engine name"
}

variable "engine_type" {
  type        = string
  description = "spark or presto"
  default     = "spark"
}

variable "cluster_type" {
  type        = string
  description = "spark_cu / spark_private / presto_cu / presto_private"
  default     = "spark_cu"
}

variable "mode" {
  type        = number
  description = "Engine mode"
  default     = 1
}

variable "auto_resume" {
  type        = bool
  description = "Auto resume"
  default     = false
}

variable "size" {
  type        = number
  description = "CU size"
  default     = 16
}

variable "min_clusters" {
  type        = number
  description = "Min clusters"
  default     = 1
}

variable "max_clusters" {
  type        = number
  description = "Max clusters"
  default     = 1
}

variable "cidr_block" {
  type        = string
  description = "Engine CIDR"
  default     = "10.255.0.0/16"
}

variable "message" {
  type        = string
  description = "Description"
  default     = "Managed by Terraform"
}

variable "image_version_name" {
  type        = string
  description = "Image version name"
  default     = "Standard-S 1.1"
}

variable "engine_exec_type" {
  type        = string
  description = "BATCH or SQL"
  default     = "BATCH"
}

variable "engine_generation" {
  type        = string
  description = "Native or SuperSQL"
  default     = "Native"
}

variable "session_resource_template" {
  type = object({
    driver_size          = optional(string, "medium")
    executor_size        = optional(string, "medium")
    executor_nums        = optional(number, 1)
    executor_max_numbers = optional(number, 7)
  })
  description = "Spark session template"
  default = {
    driver_size          = "medium"
    executor_size        = "medium"
    executor_nums        = 1
    executor_max_numbers = 7
  }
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
