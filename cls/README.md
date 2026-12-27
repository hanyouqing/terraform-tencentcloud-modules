# CLS Module

Cloud Log Service logsets and topics.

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
| [tencentcloud_cls_logset.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cls_logset) | resource |
| [tencentcloud_cls_topic.this](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/cls_topic) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name for tagging (e.g. development, staging, production) | `string` | `"development"` | no |
| <a name="input_logsets"></a> [logsets](#input\_logsets) | Map of CLS logsets | <pre>map(object({<br/>    logset_name = string<br/>    tags        = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_project"></a> [project](#input\_project) | Project name for tagging | `string` | `"tencentcloud-modules"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags applied to all resources | `map(string)` | `{}` | no |
| <a name="input_topics"></a> [topics](#input\_topics) | Map of CLS topics | <pre>map(object({<br/>    logset_key           = string<br/>    topic_name           = string<br/>    auto_split           = optional(bool, true)<br/>    max_split_partitions = optional(number, 50)<br/>    partition_count      = optional(number, 1)<br/>    period               = optional(number, 30)<br/>    storage_type         = optional(string, "hot")<br/>    describes            = optional(string, "")<br/>    hot_period           = optional(number, null)<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_logset_ids"></a> [logset\_ids](#output\_logset\_ids) | Map of CLS logset IDs |
| <a name="output_topic_ids"></a> [topic\_ids](#output\_topic\_ids) | Map of CLS topic IDs |
<!-- END_TF_DOCS -->
