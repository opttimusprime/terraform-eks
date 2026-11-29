resource "aws_secretsmanager_secret" "rabbitmq" {
  name        = "${var.project}/${var.environment}/rabbitmq"
  description = "RabbitMQ secrets"

  tags = merge(local.common_tags, {
    Component = "rabbitmq"
  })
}

resource "aws_secretsmanager_secret_version" "rabbitmq" {
  secret_id = aws_secretsmanager_secret.rabbitmq.id

  secret_string = jsonencode({
    username = var.rabbitmq_username
    password = var.rabbitmq_password
  })
}