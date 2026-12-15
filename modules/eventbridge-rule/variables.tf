variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "event_bus" {
  description = "(Optional) The name of the event bus to associate with this rule. ARNs are not supported. If you omit this, the `default` event bus is used."
  type        = string
  default     = "default"
  nullable    = false

  validation {
    condition     = can(regex("^[/\\.\\-_A-Za-z0-9]+$", var.event_bus))
    error_message = "`event_bus` must be the name of an event bus, not an ARN. Valid characters are letters, numbers, `.`, `-`, `_` and `/`."
  }
}

variable "name" {
  description = "(Required) A name of the rule for the event bus."
  type        = string
  nullable    = false
}

variable "description" {
  description = "(Optional) The description of the rule."
  type        = string
  default     = "Managed by Terraform."
  nullable    = false
}

variable "state" {
  description = <<EOF
  (Optional) The state of the rule. Valid values are `DISABLED`, `ENABLED`, and `ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS`. Defaults to `ENABLED`.
    `DISABLED` - The rule is disabled. EventBridge does not match any events against the rule.
    `ENABLED` - The rule is enabled. EventBridge matches events against the rule, except for Amazon Web Services management events delivered through CloudTrail.
    `ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS` - The rule is enabled for all events, including Amazon Web Services management events delivered through CloudTrail. Management events provide visibility into management operations that are performed on resources in your Amazon Web Services account. These are also known as control plane operations. This value is only valid for rules on the default event bus or custom event buses. It does not apply to partner event buses.
  EOF
  type        = string
  default     = "ENABLED"
  nullable    = false

  validation {
    condition     = contains(["DISABLED", "ENABLED", "ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS"], var.state)
    error_message = "Valid values for `state` are `DISABLED`, `ENABLED`, and `ENABLED_WITH_ALL_CLOUDTRAIL_MANAGEMENT_EVENTS`."
  }
}

variable "force_destroy" {
  description = "(Optional) Whether to delete the rule and its targets even if the rule is a managed rule created by an AWS service. Defaults to `false`."
  type        = bool
  default     = false
  nullable    = false
}

variable "default_execution_role" {
  description = <<EOF
  (Optional) A configuration for the default execution role to use for the rule that is used for target invocation. Use `execution_role` if `default_execution_role.enabled` is `false`. `default_execution_role` as defined below.
    (Optional) `enabled` - Whether to create the default execution role. Defaults to `true`.
    (Optional) `name` - The name of the default execution role. Defaults to `aws-eventbridge-$${var.event_bus}-rule-$${var.name}`, with `/` in the event bus name replaced by `-`.
    (Optional) `path` - The path of the default execution role. Defaults to `/`.
    (Optional) `description` - The description of the default execution role. Defaults to `Managed by Terraform.`.
    (Optional) `assumable_roles` - A set of IAM role ARNs that can be assumed by this role. Defaults to `[]`.
    (Optional) `policies` - A list of IAM policy ARNs to attach to the default execution role. Defaults to `[]`.
    (Optional) `inline_policies` - A map of inline IAM policies to attach to the default execution role. (`name` => `policy`). Defaults to `{}`.
    (Optional) `permissions_boundary` - The ARN of the IAM policy to use as permissions boundary for the default execution role.
  EOF
  type = object({
    enabled     = optional(bool, true)
    name        = optional(string)
    path        = optional(string, "/")
    description = optional(string, "Managed by Terraform.")

    assumable_roles      = optional(set(string), [])
    policies             = optional(list(string), [])
    inline_policies      = optional(map(string), {})
    permissions_boundary = optional(string)
  })
  default  = {}
  nullable = false
}

variable "execution_role" {
  description = <<EOF
  (Optional) The ARN (Amazon Resource Name) of the IAM role associated with the rule that is used for target invocation. Only required if `default_execution_role.enabled` is `false`.
  EOF
  type        = string
  default     = null
  nullable    = true
}

variable "trigger" {
  description = <<EOF
  (Required) The configuration for the rule trigger. At least one of `schedule_expression` or `event_pattern` is required. `trigger` as defined below.
    (Optional) `event_pattern` - The event pattern to trigger when an event matching the pattern occurs. This is described in a JSON object. The `event_pattern` size is 2048 by default but it is adjustable up to 4096 characters by submitting a service quota increase request.
    (Optional) `schedule_expression` - The scheduling expression. For example, `cron(0 20 * * ? *)` or `rate(5 minutes)`. Can only be used on the default event bus.
  EOF
  type = object({
    event_pattern       = optional(string)
    schedule_expression = optional(string)
  })
  default  = {}
  nullable = false

  validation {
    condition = (var.trigger.event_pattern != null
      || var.trigger.schedule_expression != null
    )
    error_message = "At least one of `schedule_expression` or `event_pattern` is required."
  }
}

variable "event_bus_targets" {
  description = <<EOF
  (Optional) The configuration to manage the specified EventBridge event bus targets for the rule. Each item of `event_bus_targets` as defined below.
    (Required) `id` - The unique ID of the target within the specified rule. Use this ID to reference the target when updating the rule.
    (Required) `event_bus` - The Amazon Resource Name (ARN) of the target event bus.

    (Optional) `execution_role` - The ARN (Amazon Resource Name) of the IAM role to be used for this target when the rule is triggered. Only required if `default_execution_role.enabled` is `false`.

    (Optional) `dead_letter_queue` - The configuration for dead-letter queue of the rule target. Dead letter queues are used for collecting and storing events that were not successfully delivered to targets. `dead_letter_queue` as defined below.
      (Optional) `enabled` - Whether to enable the dead letter queue. Defaults to `false`.
      (Optional) `sqs_queue` - The Amazon Resource Name (ARN) of the SQS queue specified as the target for the dead letter queue.
    (Optional) `retry_policy` - The configuration for retry policy of the rule target. Retry policies are used for specifying how many times to retry sending an event to a target after an error occurs. `retry_policy` as defined below.
      (Optional) `maximum_event_age` - The maximum amount of time, in seconds, to continue to make retry attempts. Defaults to `86400` (1 hour).
      (Optional) `maximum_retry_attempts` - The maximum number of times to retry sending an event to a target after an error occurs. Defaults to `185`.
  EOF
  type = list(object({
    id        = string
    event_bus = string

    execution_role = optional(string)

    dead_letter_queue = optional(object({
      enabled   = optional(bool, false)
      sqs_queue = optional(string)
    }), {})
    retry_policy = optional(object({
      maximum_event_age      = optional(number, 86400)
      maximum_retry_attempts = optional(number, 185)
    }), {})
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(var.event_bus_targets) <= 5
    error_message = "A maximum of 5 targets are allowed."
  }
  validation {
    condition = alltrue([
      for target in var.event_bus_targets :
      try(
        provider::aws::arn_parse(target.event_bus).service == "events" &&
        can(regex("^event-bus/.+$", provider::aws::arn_parse(target.event_bus).resource)),
        false,
      )
    ])
    error_message = "The `event_bus` must be an ARN of the EventBridge event bus."
  }
}

variable "api_destination_targets" {
  description = <<EOF
  (Optional) The configuration to manage the specified EventBridge API destination targets for the rule. Each item of `api_destination_targets` as defined below.
    (Required) `id` - The unique ID of the target within the specified rule. Use this ID to reference the target when updating the rule.
    (Required) `api_destination` - The Amazon Resource Name (ARN) of the target API destination.
    (Optional) `http` - The configuration for the HTTP request sent to the API destination. `http` as defined below.
      (Optional) `headers` - A map of HTTP headers to add to the request (`name` => `value`).
      (Optional) `path_parameters` - A list of values to substitute for the path parameter wildcards (`*`) of the API destination endpoint, in order.
      (Optional) `query_parameters` - A map of query string parameters to add to the request (`name` => `value`).

    (Optional) `input` - The input to send to the target. `input` as defined below.
      (Optional) `type` - Valid values are `MATCHED_EVENT`, `CONSTANT`, `JSON_PATH`, `TRANSFORMER`. Defaults to `MATCHED_EVENT`.
      (Optional) `value` - The input value to send to the target. Not required if `input.type` is `MATCHED_EVENT`.
        `CONSTANT` - Valid JSON text passed to the target.
        `JSON_PATH` - A JSON path expression that selects a portion of the event data to pass to the target.
        `TRANSFORMER` - The input transformer feature of EventBridge customizes the text from an event before it is passed to the target. You can define variables that use JSON path to reference values in the original event source.
      (Optional) `reference_variables` - A map of key-value pairs specified in the form of JSONPath (for example, `time = $.time`). Define variables that use JSON path to reference values in the original event source. Can define up to 100 variables. Only required if `input.type` is `TRANSFORMER`.

    (Optional) `execution_role` - The ARN (Amazon Resource Name) of the IAM role to be used for this target when the rule is triggered. Only required if `default_execution_role.enabled` is `false`.

    (Optional) `dead_letter_queue` - The configuration for dead-letter queue of the rule target. Dead letter queues are used for collecting and storing events that were not successfully delivered to targets. `dead_letter_queue` as defined below.
      (Optional) `enabled` - Whether to enable the dead letter queue. Defaults to `false`.
      (Optional) `sqs_queue` - The Amazon Resource Name (ARN) of the SQS queue specified as the target for the dead letter queue.
    (Optional) `retry_policy` - The configuration for retry policy of the rule target. Retry policies are used for specifying how many times to retry sending an event to a target after an error occurs. `retry_policy` as defined below.
      (Optional) `maximum_event_age` - The maximum amount of time, in seconds, to continue to make retry attempts. Defaults to `86400` (24 hours).
      (Optional) `maximum_retry_attempts` - The maximum number of times to retry sending an event to a target after an error occurs. Defaults to `185`.
  EOF
  type = list(object({
    id              = string
    api_destination = string
    http = optional(object({
      headers          = optional(map(string), {})
      path_parameters  = optional(list(string), [])
      query_parameters = optional(map(string), {})
    }), {})

    input = optional(object({
      type                = optional(string, "MATCHED_EVENT")
      value               = optional(string)
      reference_variables = optional(map(string), {})
    }), {})

    execution_role = optional(string)

    dead_letter_queue = optional(object({
      enabled   = optional(bool, false)
      sqs_queue = optional(string)
    }), {})
    retry_policy = optional(object({
      maximum_event_age      = optional(number, 86400)
      maximum_retry_attempts = optional(number, 185)
    }), {})
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(var.api_destination_targets) <= 5
    error_message = "A maximum of 5 targets are allowed."
  }
  validation {
    condition = alltrue([
      for target in var.api_destination_targets :
      try(
        provider::aws::arn_parse(target.api_destination).service == "events" &&
        can(regex("^api-destination/.+$", provider::aws::arn_parse(target.api_destination).resource)),
        false,
      )
    ])
    error_message = "The `api_destination` must be an ARN of the EventBridge API destination."
  }
  validation {
    condition = alltrue([
      for target in var.api_destination_targets :
      contains(["MATCHED_EVENT", "CONSTANT", "JSON_PATH", "TRANSFORMER"], target.input.type)
    ])
    error_message = "Valid values for `input.type` are `MATCHED_EVENT`, `CONSTANT`, `JSON_PATH`, `TRANSFORMER`."
  }
}

variable "aws_service_targets" {
  description = <<EOF
  (Optional) The configuration to manage the specified AWS service targets for the rule. Targets are the resources that are invoked when a rule is triggered. Each item of `aws_service_targets` as defined below.
    (Required) `id` - The unique ID of the target within the specified rule. Use this ID to reference the target when updating the rule.
    (Required) `type` - The AWS resource type of the target. Valid values are `API_GATEWAY_ENDPOINT`, `APPSYNC_GRAPHQL_API`, `BATCH_JOB`, `CLOUDWATCH_LOG_GROUP`, `ECS_TASK`, `FIREHOSE_DELIVERY_STREAM`, `KINESIS_STREAM`, `LAMBDA_FUNCTION`, `REDSHIFT_CLUSTER`, `SAGEMAKER_PIPELINE`, `SFN_STATE_MACHINE`, `SNS_TOPIC`, `SQS_QUEUE`, `SSM_RUN_COMMAND`.
    (Optional) `api_gateway_endpoint` - The configuration for API Gateway endpoint target. `api_gateway_endpoint` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the API Gateway endpoint to invoke, in the form of `arn:aws:execute-api:$${region}:$${account_id}:$${api_id}/$${stage}/$${method}/$${path}`. Wildcards (`*`) in the path are substituted with `http.path_parameters`.
      (Optional) `http` - The configuration for the HTTP request sent to the endpoint. `http` as defined below.
        (Optional) `headers` - A map of HTTP headers to add to the request (`name` => `value`).
        (Optional) `path_parameters` - A list of values to substitute for the path parameter wildcards (`*`) of the endpoint, in order.
        (Optional) `query_parameters` - A map of query string parameters to add to the request (`name` => `value`).
    (Optional) `appsync_graphql_api` - The configuration for AppSync GraphQL API target. `appsync_graphql_api` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the AppSync GraphQL API endpoint, in the form of `arn:aws:appsync:$${region}:$${account_id}:endpoints/graphql-api/$${api_id}`.
      (Required) `graphql_operation` - The GraphQL operation (a mutation or a query) to run against the API. Maximum of 1048576 characters.
    (Optional) `batch_job` - The configuration for Batch job target. `batch_job` as defined below.
      (Required) `job_queue` - The Amazon Resource Name (ARN) of the Batch job queue to submit the job to.
      (Required) `job_definition` - The Amazon Resource Name (ARN) or the name of the Batch job definition to use. If the revision is omitted, the latest active revision is used.
      (Required) `job_name` - The name of the submitted job.
      (Optional) `array_size` - The size of the array, if the job is an array job. Valid value is between `2` and `10000`.
      (Optional) `job_attempts` - The number of times to attempt to retry the job if it fails. Valid value is between `1` and `10`.
    (Optional) `cloudwatch_log_group` - The configuration for CloudWatch log group target. `cloudwatch_log_group` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the CloudWatch log group.
    (Optional) `ecs_task` - The configuration for ECS task target. `ecs_task` as defined below.
      (Required) `cluster` - The Amazon Resource Name (ARN) of the ECS cluster to run the task on.
      (Required) `task_definition` - The Amazon Resource Name (ARN) of the task definition to use. If the revision is omitted, the latest active revision is used.
      (Optional) `task_count` - The number of tasks to create based on the task definition. Defaults to `1`.
      (Optional) `launch_type` - The launch type on which the task is running. Valid values are `EC2`, `FARGATE` and `EXTERNAL`. If not provided, `capacity_provider_strategies` or the default capacity provider strategy of the cluster is used.
      (Optional) `platform_version` - The platform version for the task, such as `1.4.0` or `LATEST`. Only used with the `FARGATE` launch type.
      (Optional) `group` - The name of the task group to associate with the task.
      (Optional) `network` - The network configuration for the task. Required for the tasks using the `awsvpc` network mode. `network` as defined below.
        (Required) `subnets` - A set of subnet IDs associated with the task.
        (Optional) `security_groups` - A set of security group IDs associated with the task. If not provided, the default security group of the VPC is used.
        (Optional) `public_ip_enabled` - Whether to assign a public IP address to the task. Only used with the `FARGATE` launch type. Defaults to `false`.
      (Optional) `capacity_provider_strategies` - A list of capacity provider strategies to use for the task. Conflicts with `launch_type`. Each item of `capacity_provider_strategies` as defined below.
        (Required) `capacity_provider` - The short name of the capacity provider.
        (Optional) `weight` - The relative percentage of the total number of tasks launched with the capacity provider. Defaults to `0`.
        (Optional) `base` - The minimum number of tasks to run on the capacity provider. Defaults to `0`.
      (Optional) `placement_constraints` - A list of placement constraints for the task. Maximum of 10. Each item of `placement_constraints` as defined below.
        (Required) `type` - The type of the constraint. Valid values are `distinctInstance` and `memberOf`.
        (Optional) `expression` - A cluster query language expression to apply to the constraint. Only used with the `memberOf` type.
      (Optional) `placement_strategies` - A list of placement strategies for the task, in the order of evaluation. Maximum of 5. Each item of `placement_strategies` as defined below.
        (Required) `type` - The type of the strategy. Valid values are `random`, `spread` and `binpack`.
        (Optional) `field` - The field to apply the strategy against. Only used with the `spread` and `binpack` types.
      (Optional) `propagate_tags_enabled` - Whether to propagate the tags from the task definition to the task. Defaults to `false`.
      (Optional) `ecs_managed_tags_enabled` - Whether to enable the ECS managed tags for the task. Defaults to `false`.
      (Optional) `execute_command_enabled` - Whether to enable ECS Exec for the task. Defaults to `false`.
      (Optional) `tags` - A map of tags to assign to the task.
    (Optional) `firehose_delivery_stream` - The configuration for Amazon Data Firehose delivery stream target. `firehose_delivery_stream` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the Firehose delivery stream.
    (Optional) `kinesis_stream` - The configuration for Kinesis data stream target. `kinesis_stream` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the Kinesis data stream.
      (Optional) `partition_key_path` - The JSON path to be extracted from the event and used as the partition key. If not provided, the event ID is used as the partition key.
    (Optional) `lambda_function` - The configuration for Lambda function target. `lambda_function` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the Lambda function.
    (Optional) `redshift_cluster` - The configuration for Redshift cluster target, which runs a SQL statement through the Redshift Data API. `redshift_cluster` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the Redshift cluster or the Redshift Serverless workgroup.
      (Required) `database` - The name of the database to run the statement against.
      (Optional) `db_user` - The database user name to authenticate with temporary credentials. Only used with a Redshift cluster. Conflicts with `secret`.
      (Optional) `secret` - The Amazon Resource Name (ARN) of the Secrets Manager secret that contains the database credentials. Conflicts with `db_user`.
      (Optional) `sql` - The SQL statement to run.
      (Optional) `statement_name` - The name of the SQL statement.
      (Optional) `with_event_enabled` - Whether to send an event back to EventBridge after the SQL statement runs. Defaults to `false`.
    (Optional) `sagemaker_pipeline` - The configuration for SageMaker pipeline target. `sagemaker_pipeline` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the SageMaker pipeline.
      (Optional) `parameters` - A map of parameters to pass to the pipeline execution (`name` => `value`). Maximum of 200.
    (Optional) `sfn_state_machine` - The configuration for Step Functions state machine target. `sfn_state_machine` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the Step Functions state machine.
    (Optional) `sns_topic` - The configuration for SNS topic target. `sns_topic` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the SNS topic.
    (Optional) `sqs_queue` - The configuration for SQS queue target. `sqs_queue` as defined below.
      (Required) `arn` - The Amazon Resource Name (ARN) of the SQS queue.
      (Optional) `message_group_id` - The FIFO message group ID to use as the target.
    (Optional) `ssm_run_command` - The configuration for SSM run command target. `ssm_run_command` as defined below.
      (Required) `document` - The Amazon Resource Name (ARN) of the SSM document to run on the target.
      (Required) `target_selector` - The target selector as a Map of key-value pairs. Valid keys are `InstanceIds` or `tag:$${tag-name}`.

    (Optional) `input` - The input to send to the target. `input` as defined below.
      (Optional) `type` - Valid values are `MATCHED_EVENT`, `CONSTANT`, `JSON_PATH`, `TRANSFORMER`, `CHATBOT_CUSTOM_NOTIFICATION`. Defaults to `MATCHED_EVENT`.
      (Optional) `value` - The input value to send to the target. Not required if `input.type` is `MATCHED_EVENT`.
        `CONSTANT` - Valid JSON text passed to the target.
        `JSON_PATH` - A JSON path expression that selects a portion of the event data to pass to the target.
        `TRANSFORMER` - The input transformer feature of EventBridge customizes the text from an event before it is passed to the target. You can define variables that use JSON path to reference values in the original event source.
        `CHATBOT_CUSTOM_NOTIFICATION` - The extended version of `TRANSFORMER` input type.
      (Optional) `reference_variables` - A map of key-value pairs specified in the form of JSONPath (for example, `time = $.time`). Define variables that use JSON path to reference values in the original event source. Can define up to 100 variables. Only required if `input.type` is `TRANSFORMER` or `CHATBOT_CUSTOM_NOTIFICATION`.

    (Optional) `execution_role` - The ARN (Amazon Resource Name) of the IAM role to be used for this target when the rule is triggered. Only required if `default_execution_role.enabled` is `false`. Only used by the target types which are invoked with an IAM role (`API_GATEWAY_ENDPOINT`, `APPSYNC_GRAPHQL_API`, `BATCH_JOB`, `ECS_TASK`, `FIREHOSE_DELIVERY_STREAM`, `KINESIS_STREAM`, `REDSHIFT_CLUSTER`, `SAGEMAKER_PIPELINE`, `SFN_STATE_MACHINE`, `SSM_RUN_COMMAND`); the other target types are invoked through the resource-based policies of the targets.

    (Optional) `dead_letter_queue` - The configuration for dead-letter queue of the rule target. Dead letter queues are used for collecting and storing events that were not successfully delivered to targets. `dead_letter_queue` as defined below.
      (Optional) `enabled` - Whether to enable the dead letter queue. Defaults to `false`.
      (Optional) `sqs_queue` - The Amazon Resource Name (ARN) of the SQS queue specified as the target for the dead letter queue.
    (Optional) `retry_policy` - The configuration for retry policy of the rule target. Retry policies are used for specifying how many times to retry sending an event to a target after an error occurs. `retry_policy` as defined below.
      (Optional) `maximum_event_age` - The maximum amount of time, in seconds, to continue to make retry attempts. Defaults to `86400` (24 hours).
      (Optional) `maximum_retry_attempts` - The maximum number of times to retry sending an event to a target after an error occurs. Defaults to `185`.
  EOF
  type = list(object({
    id   = string
    type = string
    api_gateway_endpoint = optional(object({
      arn = string
      http = optional(object({
        headers          = optional(map(string), {})
        path_parameters  = optional(list(string), [])
        query_parameters = optional(map(string), {})
      }), {})
    }))
    appsync_graphql_api = optional(object({
      arn               = string
      graphql_operation = string
    }))
    batch_job = optional(object({
      job_queue      = string
      job_definition = string
      job_name       = string
      array_size     = optional(number)
      job_attempts   = optional(number)
    }))
    cloudwatch_log_group = optional(object({
      arn = string
    }))
    ecs_task = optional(object({
      cluster          = string
      task_definition  = string
      task_count       = optional(number, 1)
      launch_type      = optional(string)
      platform_version = optional(string)
      group            = optional(string)
      network = optional(object({
        subnets           = set(string)
        security_groups   = optional(set(string), [])
        public_ip_enabled = optional(bool, false)
      }))
      capacity_provider_strategies = optional(list(object({
        capacity_provider = string
        weight            = optional(number, 0)
        base              = optional(number, 0)
      })), [])
      placement_constraints = optional(list(object({
        type       = string
        expression = optional(string)
      })), [])
      placement_strategies = optional(list(object({
        type  = string
        field = optional(string)
      })), [])
      propagate_tags_enabled   = optional(bool, false)
      ecs_managed_tags_enabled = optional(bool, false)
      execute_command_enabled  = optional(bool, false)
      tags                     = optional(map(string), {})
    }))
    firehose_delivery_stream = optional(object({
      arn = string
    }))
    kinesis_stream = optional(object({
      arn                = string
      partition_key_path = optional(string)
    }))
    lambda_function = optional(object({
      arn = string
    }))
    redshift_cluster = optional(object({
      arn                = string
      database           = string
      db_user            = optional(string)
      secret             = optional(string)
      sql                = optional(string)
      statement_name     = optional(string)
      with_event_enabled = optional(bool, false)
    }))
    sagemaker_pipeline = optional(object({
      arn        = string
      parameters = optional(map(string), {})
    }))
    sfn_state_machine = optional(object({
      arn = string
    }))
    sns_topic = optional(object({
      arn = string
    }))
    sqs_queue = optional(object({
      arn              = string
      message_group_id = optional(string)
    }))
    ssm_run_command = optional(object({
      document        = string
      target_selector = map(list(string))
    }))

    input = optional(object({
      type                = optional(string, "MATCHED_EVENT")
      value               = optional(string)
      reference_variables = optional(map(string), {})
    }), {})

    execution_role = optional(string)

    dead_letter_queue = optional(object({
      enabled   = optional(bool, false)
      sqs_queue = optional(string)
    }), {})
    retry_policy = optional(object({
      maximum_event_age      = optional(number, 86400)
      maximum_retry_attempts = optional(number, 185)
    }), {})
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(var.aws_service_targets) <= 5
    error_message = "A maximum of 5 targets are allowed."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      contains(["API_GATEWAY_ENDPOINT", "APPSYNC_GRAPHQL_API", "BATCH_JOB", "CLOUDWATCH_LOG_GROUP", "ECS_TASK", "FIREHOSE_DELIVERY_STREAM", "KINESIS_STREAM", "LAMBDA_FUNCTION", "REDSHIFT_CLUSTER", "SAGEMAKER_PIPELINE", "SFN_STATE_MACHINE", "SNS_TOPIC", "SQS_QUEUE", "SSM_RUN_COMMAND"], target.type)
    ])
    error_message = "Valid values for `type` are `API_GATEWAY_ENDPOINT`, `APPSYNC_GRAPHQL_API`, `BATCH_JOB`, `CLOUDWATCH_LOG_GROUP`, `ECS_TASK`, `FIREHOSE_DELIVERY_STREAM`, `KINESIS_STREAM`, `LAMBDA_FUNCTION`, `REDSHIFT_CLUSTER`, `SAGEMAKER_PIPELINE`, `SFN_STATE_MACHINE`, `SNS_TOPIC`, `SQS_QUEUE`, `SSM_RUN_COMMAND`."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      anytrue([
        target.type == "API_GATEWAY_ENDPOINT" ? strcontains(target.api_gateway_endpoint.arn, ":execute-api:") : false,
        target.type == "APPSYNC_GRAPHQL_API" ? strcontains(target.appsync_graphql_api.arn, ":endpoints/graphql-api/") : false,
        target.type == "BATCH_JOB" ? strcontains(target.batch_job.job_queue, ":job-queue/") : false,
        target.type == "CLOUDWATCH_LOG_GROUP" ? try(
          provider::aws::arn_parse(target.cloudwatch_log_group.arn).service == "logs" &&
          can(regex("^log-group:.+$", provider::aws::arn_parse(target.cloudwatch_log_group.arn).resource)),
          false,
        ) : false,
        target.type == "ECS_TASK" ? strcontains(target.ecs_task.cluster, ":cluster/") && strcontains(target.ecs_task.task_definition, ":task-definition/") : false,
        target.type == "FIREHOSE_DELIVERY_STREAM" ? strcontains(target.firehose_delivery_stream.arn, ":deliverystream/") : false,
        target.type == "KINESIS_STREAM" ? strcontains(target.kinesis_stream.arn, ":stream/") : false,
        target.type == "LAMBDA_FUNCTION" ? strcontains(target.lambda_function.arn, ":function:") : false,
        target.type == "REDSHIFT_CLUSTER" ? (strcontains(target.redshift_cluster.arn, ":cluster:") || strcontains(target.redshift_cluster.arn, ":workgroup/")) : false,
        target.type == "SAGEMAKER_PIPELINE" ? strcontains(target.sagemaker_pipeline.arn, ":pipeline/") : false,
        target.type == "SFN_STATE_MACHINE" ? strcontains(target.sfn_state_machine.arn, ":stateMachine:") : false,
        target.type == "SNS_TOPIC" ? try(
          provider::aws::arn_parse(target.sns_topic.arn).service == "sns" &&
          provider::aws::arn_parse(target.sns_topic.arn).resource != "",
          false,
        ) : false,
        target.type == "SQS_QUEUE" ? try(
          provider::aws::arn_parse(target.sqs_queue.arn).service == "sqs" &&
          provider::aws::arn_parse(target.sqs_queue.arn).resource != "",
          false,
        ) : false,
        target.type == "SSM_RUN_COMMAND" ? try(
          provider::aws::arn_parse(target.ssm_run_command.document).service == "ssm" &&
          can(regex("^document/.+$", provider::aws::arn_parse(target.ssm_run_command.document).resource)),
          false,
        ) : false,
      ])
    ])
    error_message = "Valid ARN (Amazon Resource Name) for the target AWS resource is required depending on the value of `type`."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      alltrue([
        target.batch_job.array_size == null || (coalesce(target.batch_job.array_size, 2) >= 2 && coalesce(target.batch_job.array_size, 2) <= 10000),
        target.batch_job.job_attempts == null || (coalesce(target.batch_job.job_attempts, 1) >= 1 && coalesce(target.batch_job.job_attempts, 1) <= 10),
      ])
      if target.type == "BATCH_JOB"
    ])
    error_message = "Valid value for `batch_job.array_size` is between `2` and `10000`, and for `batch_job.job_attempts` is between `1` and `10`."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      alltrue([
        target.redshift_cluster.db_user == null || target.redshift_cluster.secret == null,
        target.redshift_cluster.db_user == null || strcontains(target.redshift_cluster.arn, ":cluster:"),
      ])
      if target.type == "REDSHIFT_CLUSTER"
    ])
    error_message = "`redshift_cluster.db_user` conflicts with `redshift_cluster.secret`, and is only supported for a Redshift cluster (not a Redshift Serverless workgroup)."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      length(target.sagemaker_pipeline.parameters) <= 200
      if target.type == "SAGEMAKER_PIPELINE"
    ])
    error_message = "A maximum of 200 `sagemaker_pipeline.parameters` are allowed."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      alltrue([
        target.ecs_task.launch_type == null || contains(["EC2", "FARGATE", "EXTERNAL"], target.ecs_task.launch_type),
        target.ecs_task.launch_type == null || length(target.ecs_task.capacity_provider_strategies) == 0,
        length(target.ecs_task.placement_constraints) <= 10,
        length(target.ecs_task.placement_strategies) <= 5,
        alltrue([
          for constraint in target.ecs_task.placement_constraints :
          contains(["distinctInstance", "memberOf"], constraint.type)
        ]),
        alltrue([
          for strategy in target.ecs_task.placement_strategies :
          contains(["random", "spread", "binpack"], strategy.type)
        ]),
      ])
      if target.type == "ECS_TASK"
    ])
    error_message = "Valid values for `ecs_task.launch_type` are `EC2`, `FARGATE`, `EXTERNAL` and it conflicts with `ecs_task.capacity_provider_strategies`. A maximum of 10 `ecs_task.placement_constraints` (`distinctInstance`, `memberOf`) and 5 `ecs_task.placement_strategies` (`random`, `spread`, `binpack`) are allowed."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      alltrue([
        for key in keys(target.ssm_run_command.target_selector) :
        key == "InstanceIds" || startswith(key, "tag:")
      ])
      if target.type == "SSM_RUN_COMMAND"
    ])
    error_message = "Valid keys for `target_selector` are `InstanceIds` or `tag:$${tag-name}`."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      alltrue([
        for value in values(target.ssm_run_command.target_selector) :
        length(value) > 0
      ])
      if target.type == "SSM_RUN_COMMAND"
    ])
    error_message = "At least one value for each key of `target_selector` is required."
  }
  validation {
    condition = alltrue([
      for target in var.aws_service_targets :
      contains(["MATCHED_EVENT", "CONSTANT", "JSON_PATH", "TRANSFORMER", "CHATBOT_CUSTOM_NOTIFICATION"], target.input.type)
    ])
    error_message = "Valid values for `input.type` are `MATCHED_EVENT`, `CONSTANT`, `JSON_PATH`, `TRANSFORMER`, `CHATBOT_CUSTOM_NOTIFICATION`."
  }
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "module_tags_enabled" {
  description = "(Optional) Whether to create AWS Resource Tags for the module information."
  type        = bool
  default     = true
  nullable    = false
}


###################################################
# Resource Group
###################################################

variable "resource_group" {
  description = <<EOF
  (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.
    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.
    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.
    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`.
  EOF
  type = object({
    enabled     = optional(bool, true)
    name        = optional(string, "")
    description = optional(string, "Managed by Terraform.")
  })
  default  = {}
  nullable = false
}
