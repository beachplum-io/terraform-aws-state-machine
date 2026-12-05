###############
#   OUTPUTS   #
###############

output "role_arn" {
  description = "State Machine IAM Role ARN"
  value       = aws_iam_role.role.arn
}

output "state_machine_arn" {
  description = "State Machine ARN"
  value       = aws_sfn_state_machine.this.arn
}
