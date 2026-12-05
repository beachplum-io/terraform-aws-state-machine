##############
#   LOCALS   #
##############

locals {
  template = yamldecode(templatestring(var.template_string, var.template_values))

  role          = local.template.Role
  state_machine = local.template.StateMachine
}

################
#   IAM ROLE   #
################

resource "aws_iam_role" "role" {
  name        = local.role.Name
  description = try(local.role.Description, null)

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AssumeApiGateway"
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "states.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "inline_policies" {
  for_each = local.role.InlinePolicies

  name   = each.key
  policy = jsonencode(each.value)
  role   = aws_iam_role.role.id
}

#####################
#   STATE MACHINE   #
#####################

resource "aws_sfn_state_machine" "this" {
  role_arn = aws_iam_role.role.arn

  definition = jsonencode(local.state_machine.Definition)

  name        = try(local.state_machine.Name, null)
  name_prefix = try(local.state_machine.NamePrefix, null)
  publish     = try(local.state_machine.Publish, null)
  tags        = try(local.state_machine.Tags, null)
  type        = try(local.state_machine.Type, null)


  dynamic "encryption_configuration" {
    for_each = toset(try(local.state_machine.EncryptionConfiguration, null) == null ? [] : [local.state_machine.LoggingConfiguration])

    content {
      kms_key_id                        = try(encryption_configuration.value.KmsKeyId, null)
      type                              = encryption_configuration.value.Type
      kms_data_key_reuse_period_seconds = try(encryption_configuration.value.KmsDataKeyReusePeriodSeconds, null)
    }
  }

  dynamic "logging_configuration" {
    for_each = toset(try(local.state_machine.LoggingConfiguration, null) == null ? [] : [local.state_machine.LoggingConfiguration])

    content {
      include_execution_data = try(logging_configuration.value.IncludeExecutionData, null)
      level                  = try(logging_configuration.value.Level, null)
      log_destination        = try(logging_configuration.value.LogDestination, null)
    }
  }

  dynamic "tracing_configuration" {
    for_each = toset(try(local.state_machine.TracingConfiguration, null) == null ? [] : [local.state_machine.LoggingConfiguration])

    content {
      enabled = try(tracing_configuration.value.Enabled, false)
    }
  }
}
