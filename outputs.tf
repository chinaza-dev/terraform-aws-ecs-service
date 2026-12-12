output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.this.name
}

output "task_definition_arn" {
  description = "Current task definition revision."
  value       = aws_ecs_task_definition.this.arn
}

output "target_group_arn" {
  description = "Target group receiving traffic for this service."
  value       = aws_lb_target_group.this.arn
}

output "service_security_group_id" {
  description = "Security group attached to the tasks (allow it in databases, caches, etc.)."
  value       = aws_security_group.service.id
}

output "task_role_arn" {
  description = "IAM role assumed by the application."
  value       = aws_iam_role.task.arn
}

output "log_group_name" {
  description = "CloudWatch log group for container output."
  value       = aws_cloudwatch_log_group.this.name
}
