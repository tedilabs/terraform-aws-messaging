# sns-fifo-topic

This module creates following resources.

- `aws_sns_topic`
- `aws_sns_topic_policy` (optional)
- `aws_sns_topic_subscription` (optional)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.12 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.12 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | tedilabs/misc/aws//modules/resource-group | ~> 0.13.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_sns_topic.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_policy) | resource |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name of the SNS topic. Topic names must be made up of only uppercase and lowercase ASCII letters, numbers, underscores, and hyphens, and must be between 1 and 256 characters long. For a FIFO (first-in-first-out) topic, the name must end with the `.fifo` suffix. | `string` | n/a | yes |
| <a name="input_content_based_deduplication"></a> [content\_based\_deduplication](#input\_content\_based\_deduplication) | (Optional) Whether to enable default message deduplication based on message content. If set to `false`, a deduplication ID must be provided for every publish request. | `bool` | `false` | no |
| <a name="input_delivery_status_logging"></a> [delivery\_status\_logging](#input\_delivery\_status\_logging) | (Optional) A configuration for the delivery status logging of the SNS topic. Amazon SNS logs the delivery status of notification messages sent to the endpoints of the supported types to CloudWatch Logs. Each key of `delivery_status_logging` is an endpoint type as defined below.<br/>    (Optional) `application` - The configuration for the delivery status logging of the platform application endpoints.<br/>    (Optional) `firehose` - The configuration for the delivery status logging of the Amazon Data Firehose endpoints.<br/>    (Optional) `http` - The configuration for the delivery status logging of the HTTP/S endpoints.<br/>    (Optional) `lambda` - The configuration for the delivery status logging of the Lambda function endpoints.<br/>    (Optional) `sqs` - The configuration for the delivery status logging of the SQS queue endpoints.<br/>  Each value of `delivery_status_logging` as defined below.<br/>    (Optional) `enabled` - Whether to enable the delivery status logging for the endpoint type. Defaults to `false`.<br/>    (Optional) `success_feedback_role` - The ARN of the IAM role permitted to receive success feedback for the endpoint type. At least one of `success_feedback_role` or `failure_feedback_role` is required if `enabled` is `true`.<br/>    (Optional) `success_feedback_sample_rate` - The percentage of successful deliveries to log. Valid value is between `0` and `100`. Defaults to `100`.<br/>    (Optional) `failure_feedback_role` - The ARN of the IAM role permitted to receive failure feedback for the endpoint type. At least one of `success_feedback_role` or `failure_feedback_role` is required if `enabled` is `true`. | <pre>object({<br/>    application = optional(object({<br/>      enabled                      = optional(bool, false)<br/>      success_feedback_role        = optional(string)<br/>      success_feedback_sample_rate = optional(number, 100)<br/>      failure_feedback_role        = optional(string)<br/>    }), {})<br/>    firehose = optional(object({<br/>      enabled                      = optional(bool, false)<br/>      success_feedback_role        = optional(string)<br/>      success_feedback_sample_rate = optional(number, 100)<br/>      failure_feedback_role        = optional(string)<br/>    }), {})<br/>    http = optional(object({<br/>      enabled                      = optional(bool, false)<br/>      success_feedback_role        = optional(string)<br/>      success_feedback_sample_rate = optional(number, 100)<br/>      failure_feedback_role        = optional(string)<br/>    }), {})<br/>    lambda = optional(object({<br/>      enabled                      = optional(bool, false)<br/>      success_feedback_role        = optional(string)<br/>      success_feedback_sample_rate = optional(number, 100)<br/>      failure_feedback_role        = optional(string)<br/>    }), {})<br/>    sqs = optional(object({<br/>      enabled                      = optional(bool, false)<br/>      success_feedback_role        = optional(string)<br/>      success_feedback_sample_rate = optional(number, 100)<br/>      failure_feedback_role        = optional(string)<br/>    }), {})<br/>  })</pre> | `{}` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | (Optional) The display name to use for a topic with SMS subscriptions. | `string` | `""` | no |
| <a name="input_encryption_at_rest"></a> [encryption\_at\_rest](#input\_encryption\_at\_rest) | (Optional) A configuration to encrypt at rest in the SNS topic. Amazon SNS provides in-transit encryption by default. Enabling server-side encryption adds at-rest encryption to your topic. Amazon SNS encrypts your message as soon as it is received. The message is decrypted immediately prior to delivery. `encryption_at_rest` as defined below.<br/>    (Optional) `enabled` - Whether to enable encryption at rest. Defaults to `false`.<br/>    (Optional) `kms_key` - The KMS key used for the encryption. Accepts the key ID, key ARN, alias name or alias ARN. Only used if `enabled` is `true`. Defaults to `alias/aws/sns`, the AWS managed key for Amazon SNS. AWS services such as CloudWatch alarms, EventBridge and S3 event notifications can not publish to a topic encrypted with the AWS managed key. Use a customer managed key for such topics. | <pre>object({<br/>    enabled = optional(bool, false)<br/>    kms_key = optional(string, "alias/aws/sns")<br/>  })</pre> | `{}` | no |
| <a name="input_message_archiving"></a> [message\_archiving](#input\_message\_archiving) | (Optional) A configuration for message archiving of the FIFO topic. Amazon SNS stores the messages published to the topic in an archive, so that subscribers can replay them later. `message_archiving` as defined below.<br/>    (Optional) `enabled` - Whether to enable message archiving. Defaults to `false`.<br/>    (Optional) `retention_in_days` - The number of days to retain messages in the archive. Valid value is between `1` and `365`. Defaults to `30`. | <pre>object({<br/>    enabled           = optional(bool, false)<br/>    retention_in_days = optional(number, 30)<br/>  })</pre> | `{}` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module informations. | `bool` | `true` | no |
| <a name="input_policy"></a> [policy](#input\_policy) | (Optional) A valid policy JSON document. The resource-based policy defines who can publish or subscribe to the SNS topic. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configurations of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_signature_version"></a> [signature\_version](#input\_signature\_version) | (Optional) The signature version corresponds to the hashing algorithm used while creating the signature of the notifications, subscription confirmations, or unsubscribe confirmation messages sent by Amazon SNS. Defaults to `1`. | `number` | `1` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_throughput_scope"></a> [throughput\_scope](#input\_throughput\_scope) | (Optional) The throughput scope of the FIFO topic. Valid values are `TOPIC` and `MESSAGE_GROUP`. Defaults to `TOPIC`.<br/>    `TOPIC` - The throughput quota of the FIFO topic applies to the entire topic.<br/>    `MESSAGE_GROUP` - The throughput quota of the FIFO topic applies to each message group individually, so the topic can scale beyond the topic-level quota by spreading messages across message groups. | `string` | `"TOPIC"` | no |
| <a name="input_xray_tracing_enabled"></a> [xray\_tracing\_enabled](#input\_xray\_tracing\_enabled) | (Optional) Whether to activate AWS X-Ray Active Tracing mode for the SNS topic. If set to Active, Amazon SNS will vend X-Ray segment data to topic owner account if the sampled flag in the tracing header is true. Defaults to `false`, and the topic passes through the tracing header it receives from an Amazon SNS publisher to its subscriptions. | `bool` | `false` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the SNS topic. |
| <a name="output_content_based_deduplication"></a> [content\_based\_deduplication](#output\_content\_based\_deduplication) | Whether to enable default message deduplication based on message content. |
| <a name="output_delivery_status_logging"></a> [delivery\_status\_logging](#output\_delivery\_status\_logging) | The configuration for the delivery status logging of the SNS topic, keyed by endpoint type. |
| <a name="output_display_name"></a> [display\_name](#output\_display\_name) | The display name for a topic with SMS subscriptions. |
| <a name="output_encryption_at_rest"></a> [encryption\_at\_rest](#output\_encryption\_at\_rest) | A configuration to encrypt at rest in the SNS topic. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the SNS topic. |
| <a name="output_message_archiving"></a> [message\_archiving](#output\_message\_archiving) | The configuration for message archiving of the FIFO topic.<br/>    `enabled` - Whether message archiving is enabled.<br/>    `retention_in_days` - The number of days to retain messages in the archive.<br/>    `beginning_archive_time` - The oldest timestamp at which a FIFO topic subscriber can start a replay. |
| <a name="output_name"></a> [name](#output\_name) | The name for the SNS topic. |
| <a name="output_owner"></a> [owner](#output\_owner) | The AWS Account ID of the SNS topic owner. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region this module resources resides in. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_signature_version"></a> [signature\_version](#output\_signature\_version) | The signature version corresponds to the hashing algorithm used while creating the signature of the notifications, subscription confirmations, or unsubscribe confirmation messages sent by Amazon SNS. |
| <a name="output_throughput_scope"></a> [throughput\_scope](#output\_throughput\_scope) | The throughput scope of the FIFO topic. |
| <a name="output_type"></a> [type](#output\_type) | The type of the SNS topic. |
| <a name="output_xray_tracing_enabled"></a> [xray\_tracing\_enabled](#output\_xray\_tracing\_enabled) | Whether to activate AWS X-Ray Active Tracing mode for the SNS topic. |
<!-- END_TF_DOCS -->
