variable "cluster_name" {
  type        = string
  description = "TKE cluster name"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Worker subnet IDs"
}

variable "cluster_version" {
  type        = string
  description = "Kubernetes version"
  default     = "1.28.3"
}

variable "cluster_cidr" {
  type        = string
  description = "Pod CIDR (must not overlap VPC)"
  default     = "172.16.0.0/16"
}

variable "service_cidr" {
  type        = string
  description = "Service CIDR"
  default     = "192.168.128.0/17"
}

variable "cluster_max_pod_num" {
  type        = number
  description = "Max pods per node"
  default     = 64
}

variable "cluster_max_service_num" {
  type        = number
  description = "Max services in cluster"
  default     = 1024
}

variable "cluster_os" {
  type        = string
  description = "Node OS"
  default     = "tlinux2.2(tkernel3)x86_64"
}

variable "cluster_deploy_type" {
  type        = string
  description = "MANAGED_CLUSTER or INDEPENDENT_CLUSTER"
  default     = "MANAGED_CLUSTER"
}

variable "network_type" {
  type        = string
  description = "GR or VPC-CNI"
  default     = "GR"
}

variable "deletion_protection" {
  type        = bool
  description = "Enable deletion protection"
  default     = true
}

variable "worker_instances" {
  type = list(object({
    instance_type        = string
    availability_zone    = string
    subnet_id            = string
    instance_charge_type = optional(string, "POSTPAID_BY_HOUR")
    system_disk_type     = optional(string, "CLOUD_PREMIUM")
    system_disk_size     = optional(number, 50)
    data_disk_type       = optional(string, "CLOUD_PREMIUM")
    data_disk_size       = optional(number, 100)
    desired_count        = optional(number, 1)
  }))
  description = "Managed node pool worker configuration"
  default     = []
}

variable "node_pool_name" {
  type        = string
  description = "Node pool name"
  default     = "default-pool"
}

variable "create_node_pool" {
  type        = bool
  description = "Create a managed node pool"
  default     = true
}

variable "project" {
  type        = string
  description = "Project name for tagging"
  default     = "tencentcloud-modules"
}

variable "environment" {
  type        = string
  description = "Environment name for tagging (e.g. development, staging, production)"
  default     = "development"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources"
  default     = {}
}
