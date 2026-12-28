variable "project" { type = string }

variable "discord_token_value" {
  type      = string
  sensitive = true
}

variable "owm_api_key_value" {
  type      = string
  sensitive = true
}

variable "mongodb_connection_value" {
  type      = string
  sensitive = true
}

variable "lavalink_password_value" {
  type      = string
  sensitive = true
}

resource "aws_secretsmanager_secret" "discord_token" {
  name        = "${var.project}/discord-token"
  description = "Discord bot token"

  tags = { Name = "${var.project}-discord-token" }
}

resource "aws_secretsmanager_secret" "owm_api_key" {
  name        = "${var.project}/owm-api-key"
  description = "OpenWeatherMap API key"

  tags = { Name = "${var.project}-owm-api-key" }
}

resource "aws_secretsmanager_secret" "mongodb_connection" {
  name        = "${var.project}/mongodb-connection"
  description = "MongoDB Atlas connection string"

  tags = { Name = "${var.project}-mongodb-connection" }
}

resource "aws_secretsmanager_secret" "lavalink_password" {
  name        = "${var.project}/lavalink-password"
  description = "Lavalink server password"

  tags = { Name = "${var.project}-lavalink-password" }
}

resource "aws_secretsmanager_secret_version" "discord_token" {
  secret_id     = aws_secretsmanager_secret.discord_token.id
  secret_string = var.discord_token_value

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret_version" "owm_api_key" {
  secret_id     = aws_secretsmanager_secret.owm_api_key.id
  secret_string = var.owm_api_key_value != "" ? var.owm_api_key_value : "not-configured"

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret_version" "mongodb_connection" {
  secret_id     = aws_secretsmanager_secret.mongodb_connection.id
  secret_string = var.mongodb_connection_value

  lifecycle {
    ignore_changes = [secret_string]
  }
}

resource "aws_secretsmanager_secret_version" "lavalink_password" {
  secret_id     = aws_secretsmanager_secret.lavalink_password.id
  secret_string = var.lavalink_password_value

  lifecycle {
    ignore_changes = [secret_string]
  }
}

data "aws_secretsmanager_secret" "luckymonkey_api_key" {
  name = "luckymonkey/prod/api-key"
}

data "aws_secretsmanager_secret" "luckymonkey_jwt_signing_key" {
  name = "luckymonkey/prod/jwt-signing-key"
}

output "discord_token_arn" { value = aws_secretsmanager_secret.discord_token.arn }
output "owm_api_key_arn" { value = aws_secretsmanager_secret.owm_api_key.arn }
output "mongodb_connection_arn" { value = aws_secretsmanager_secret.mongodb_connection.arn }
output "lavalink_password_arn" { value = aws_secretsmanager_secret.lavalink_password.arn }
output "luckymonkey_api_key_arn" { value = data.aws_secretsmanager_secret.luckymonkey_api_key.arn }
output "luckymonkey_jwt_signing_key_arn" { value = data.aws_secretsmanager_secret.luckymonkey_jwt_signing_key.arn }
output "all_arns" {
  value = [
    aws_secretsmanager_secret.discord_token.arn,
    aws_secretsmanager_secret.owm_api_key.arn,
    aws_secretsmanager_secret.mongodb_connection.arn,
    aws_secretsmanager_secret.lavalink_password.arn,
    data.aws_secretsmanager_secret.luckymonkey_api_key.arn,
    data.aws_secretsmanager_secret.luckymonkey_jwt_signing_key.arn,
  ]
}
