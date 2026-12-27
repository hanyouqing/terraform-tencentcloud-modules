# TKE Module

Managed Tencent Kubernetes Engine cluster with optional autoscaling node pool.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.2 |
| <a name="requirement_tencentcloud"></a> [tencentcloud](#requirement\_tencentcloud) | ~> 1.83 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_tencentcloud"></a> [tencentcloud](#provider\_tencentcloud) | ~> 1.83 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [tencentcloud_kubernetes_cluster.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/kubernetes_cluster) | resource |
| [tencentcloud_kubernetes_node_pool.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/kubernetes_node_pool) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_cidr"></a> [cluster\_cidr](#input\_cluster\_cidr) | Pod CIDR (must not overlap VPC) | `string` | `"172.16.0.0/16"` | no |
| <a name="input_cluster_deploy_type"></a> [cluster\_deploy\_type](#input\_cluster\_deploy\_type) | MANAGED\_CLUSTER or INDEPENDENT\_CLUSTER | `string` | `"MANAGED_CLUSTER"` | no |
| <a name="input_cluster_max_pod_num"></a> [cluster\_max\_pod\_num](#input\_cluster\_max\_pod\_num) | Max pods per node | `number` | `64` | no |
| <a name="input_cluster_max_service_num"></a> [cluster\_max\_service\_num](#input\_cluster\_max\_service\_num) | Max services in cluster | `number` | `1024` | no |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | TKE cluster name | `string` | n/a | yes |
| <a name="input_cluster_os"></a> [cluster\_os](#input\_cluster\_os) | Node OS | `string` | `"tlinux2.2(tkernel3)x86_64"` | no |
| <a name="input_cluster_version"></a> [cluster\_version](#input\_cluster\_version) | Kubernetes version | `string` | `"1.28.3"` | no |
| <a name="input_create_node_pool"></a> [create\_node\_pool](#input\_create\_node\_pool) | Create a managed node pool | `bool` | `true` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Enable deletion protection | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_network_type"></a> [network\_type](#input\_network\_type) | GR or VPC-CNI | `string` | `"GR"` | no |
| <a name="input_node_pool_name"></a> [node\_pool\_name](#input\_node\_pool\_name) | Node pool name | `string` | `"default-pool"` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_service_cidr"></a> [service\_cidr](#input\_service\_cidr) | Service CIDR | `string` | `"192.168.128.0/17"` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Worker subnet IDs | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC ID | `string` | n/a | yes |
| <a name="input_worker_instances"></a> [worker\_instances](#input\_worker\_instances) | Managed node pool worker configuration | <pre>list(object({<br/>    instance_type        = string<br/>    availability_zone    = string<br/>    subnet_id            = string<br/>    instance_charge_type = optional(string, "POSTPAID_BY_HOUR")<br/>    system_disk_type     = optional(string, "CLOUD_PREMIUM")<br/>    system_disk_size     = optional(number, 50)<br/>    data_disk_type       = optional(string, "CLOUD_PREMIUM")<br/>    data_disk_size       = optional(number, 100)<br/>    desired_count        = optional(number, 1)<br/>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cluster_id"></a> [cluster\_id](#output\_cluster\_id) | TKE cluster ID |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | TKE cluster name |
| <a name="output_kube_config"></a> [kube\_config](#output\_kube\_config) | Kubeconfig (sensitive) |
| <a name="output_node_pool_id"></a> [node\_pool\_id](#output\_node\_pool\_id) | Managed node pool ID |
<!-- END_TF_DOCS -->
