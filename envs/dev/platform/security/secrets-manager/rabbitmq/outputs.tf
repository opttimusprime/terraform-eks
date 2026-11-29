output "rabbitmq_secret_name" {
  description = "RabbitMQ Secrets Manager secret name"
  value       = aws_secretsmanager_secret.rabbitmq.name
}

output "rabbitmq_secret_arn" {
  description = "RabbitMQ Secrets Manager secret ARN"
  value       = aws_secretsmanager_secret.rabbitmq.arn
}