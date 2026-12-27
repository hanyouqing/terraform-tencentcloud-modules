# Oceanus Module

Tencent Cloud Oceanus (Flink) stream computing: folders, jobs, and JAR resources.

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
| [tencentcloud_oceanus_folder.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/oceanus_folder) | resource |
| [tencentcloud_oceanus_job.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/oceanus_job) | resource |
| [tencentcloud_oceanus_resource.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/oceanus_resource) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging | `string` | `"development"` | no |
| <a name="input_folders"></a> [folders](#input\_folders) | Map of Oceanus folders | <pre>map(object({<br/>    folder_name = string<br/>    parent_id   = optional(string, "root")<br/>    folder_type = optional(number, 0)<br/>  }))</pre> | `{}` | no |
| <a name="input_jobs"></a> [jobs](#input\_jobs) | Map of Oceanus jobs (1=SQL, 2=JAR; cluster\_type 1=shared 2=exclusive) | <pre>map(object({<br/>    name          = string<br/>    job_type      = number<br/>    cluster_type  = number<br/>    cluster_id    = optional(string)<br/>    cu_mem        = optional(number, 4)<br/>    remark        = optional(string)<br/>    folder_key    = optional(string)<br/>    folder_id     = optional(string)<br/>    flink_version = optional(string, "Flink-1.16")<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_resources"></a> [resources](#input\_resources) | Map of Oceanus JAR/resources stored in COS | <pre>map(object({<br/>    name                   = string<br/>    resource_type          = optional(number, 1)<br/>    remark                 = optional(string)<br/>    resource_config_remark = optional(string)<br/>    folder_key             = optional(string)<br/>    folder_id              = optional(string)<br/>    bucket                 = string<br/>    path                   = string<br/>    region                 = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags | `map(string)` | `{}` | no |
| <a name="input_work_space_id"></a> [work\_space\_id](#input\_work\_space\_id) | Oceanus workspace SerialId | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_folder_ids"></a> [folder\_ids](#output\_folder\_ids) | Map of folder keys to IDs |
| <a name="output_job_ids"></a> [job\_ids](#output\_job\_ids) | Map of job keys to IDs |
| <a name="output_resource_ids"></a> [resource\_ids](#output\_resource\_ids) | Map of resource keys to IDs |
<!-- END_TF_DOCS -->
