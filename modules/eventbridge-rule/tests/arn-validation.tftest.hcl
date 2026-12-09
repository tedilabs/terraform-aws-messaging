mock_provider "aws" {
}

mock_provider "telemetry" {}

variables {
  name                   = "arn-test"
  region                 = "us-east-1"
  telemetry              = { enabled = false }
  resource_group         = { enabled = false }
  trigger                = { schedule_expression = "rate(5 minutes)" }
  default_execution_role = { enabled = false }
  execution_role         = "arn:aws:iam::123456789012:role/example"
}

run "no_targets" {
  command = plan
}

run "event_bus_targets_commercial" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "arn:aws:events:us-east-1:123456789012:event-bus/example" }]
  }
}

run "event_bus_targets_govcloud" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "arn:aws-us-gov:events:us-gov-west-1:123456789012:event-bus/example" }]
  }
}

run "event_bus_targets_china" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "arn:aws-cn:events:cn-north-1:123456789012:event-bus/example" }]
  }
}

run "event_bus_targets_malformed" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "not-an-arn:event-bus/example" }]
  }

  expect_failures = [var.event_bus_targets]
}

run "event_bus_targets_wrong_service" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "arn:aws:s3:us-east-1:123456789012:event-bus/example" }]
  }

  expect_failures = [var.event_bus_targets]
}

run "event_bus_targets_wrong_resource" {
  command = plan

  variables {
    event_bus_targets = [{ id = "target", event_bus = "arn:aws:events:us-east-1:123456789012:rule/example" }]
  }

  expect_failures = [var.event_bus_targets]
}

run "api_destination_targets_commercial" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "arn:aws:events:us-east-1:123456789012:api-destination/example/uuid" }]
  }
}

run "api_destination_targets_govcloud" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "arn:aws-us-gov:events:us-gov-west-1:123456789012:api-destination/example/uuid" }]
  }
}

run "api_destination_targets_china" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "arn:aws-cn:events:cn-north-1:123456789012:api-destination/example/uuid" }]
  }
}

run "api_destination_targets_malformed" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "not-an-arn:api-destination/example/uuid" }]
  }

  expect_failures = [var.api_destination_targets]
}

run "api_destination_targets_wrong_service" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "arn:aws:s3:us-east-1:123456789012:api-destination/example/uuid" }]
  }

  expect_failures = [var.api_destination_targets]
}

run "api_destination_targets_wrong_resource" {
  command = plan

  variables {
    api_destination_targets = [{ id = "target", api_destination = "arn:aws:events:us-east-1:123456789012:rule/example" }]
  }

  expect_failures = [var.api_destination_targets]
}

run "cloudwatch_log_group_commercial" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/events/example" } }]
  }
}

run "cloudwatch_log_group_govcloud" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "arn:aws-us-gov:logs:us-gov-west-1:123456789012:log-group:/aws/events/example" } }]
  }
}

run "cloudwatch_log_group_china" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "arn:aws-cn:logs:cn-north-1:123456789012:log-group:/aws/events/example" } }]
  }
}

run "cloudwatch_log_group_malformed" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "not-an-arn:logs:log-group:/aws/events/example" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "cloudwatch_log_group_wrong_service" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "arn:aws:s3:us-east-1:123456789012:log-group:/aws/events/example" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "cloudwatch_log_group_empty_resource" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "CLOUDWATCH_LOG_GROUP", cloudwatch_log_group = { arn = "arn:aws:logs:us-east-1:123456789012:" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sns_topic_commercial" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "arn:aws:sns:us-east-1:123456789012:example" } }]
  }
}

run "sns_topic_govcloud" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "arn:aws-us-gov:sns:us-gov-west-1:123456789012:example" } }]
  }
}

run "sns_topic_china" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "arn:aws-cn:sns:cn-north-1:123456789012:example" } }]
  }
}

run "sns_topic_malformed" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "not-an-arn:sns:example" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sns_topic_wrong_service" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "arn:aws:s3:us-east-1:123456789012:example" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sns_topic_empty_resource" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SNS_TOPIC", sns_topic = { arn = "arn:aws:sns:us-east-1:123456789012:" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sqs_queue_commercial" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "arn:aws:sqs:us-east-1:123456789012:example.fifo" } }]
  }
}

run "sqs_queue_govcloud" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "arn:aws-us-gov:sqs:us-gov-west-1:123456789012:example.fifo" } }]
  }
}

run "sqs_queue_china" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "arn:aws-cn:sqs:cn-north-1:123456789012:example.fifo" } }]
  }
}

run "sqs_queue_malformed" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "not-an-arn:sqs:example.fifo" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sqs_queue_wrong_service" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "arn:aws:s3:us-east-1:123456789012:example.fifo" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "sqs_queue_empty_resource" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SQS_QUEUE", sqs_queue = { arn = "arn:aws:sqs:us-east-1:123456789012:" } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "ssm_run_command_commercial" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "arn:aws:ssm:us-east-1:123456789012:document/AWS-RunShellScript", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }
}

run "ssm_run_command_govcloud" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "arn:aws-us-gov:ssm:us-gov-west-1:123456789012:document/AWS-RunShellScript", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }
}

run "ssm_run_command_china" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "arn:aws-cn:ssm:cn-north-1:123456789012:document/AWS-RunShellScript", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }
}

run "ssm_run_command_malformed" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "not-an-arn:ssm:document/AWS-RunShellScript", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "ssm_run_command_wrong_service" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "arn:aws:s3:us-east-1:123456789012:document/AWS-RunShellScript", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }

  expect_failures = [var.aws_service_targets]
}

run "ssm_run_command_empty_resource" {
  command = plan

  variables {
    aws_service_targets = [{ id = "target", type = "SSM_RUN_COMMAND", ssm_run_command = { document = "arn:aws:ssm:us-east-1:123456789012:", target_selector = { InstanceIds = ["i-0123456789abcdef0"] } } }]
  }

  expect_failures = [var.aws_service_targets]
}
