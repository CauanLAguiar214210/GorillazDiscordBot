output "aws_account_id" {
  description = "ID da conta AWS alvo"
  value       = var.aws_account_id
}

output "ecr_repository_url" {
  description = "URL do repositorio ECR do bot"
  value       = module.ecr.repository_url
}

output "lavalink_repository_url" {
  description = "URL do repositorio ECR do Lavalink"
  value       = module.ecr.lavalink_repository_url
}

output "luckymonkey_repository_url" {
  description = "URL do repositorio ECR do LuckyMonkey"
  value       = module.ecr.luckymonkey_repository_url
}

output "ecs_cluster_name" {
  description = "Nome do cluster ECS"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Nome do servico ECS"
  value       = module.ecs.service_name
}

output "ecs_task_definition_arn" {
  description = "ARN da task definition"
  value       = module.ecs.task_definition_arn
}

output "discord_token_arn" {
  description = "ARN do secret do Discord Token"
  value       = module.secrets.discord_token_arn
}

output "owm_api_key_arn" {
  description = "ARN do secret da OWM API Key"
  value       = module.secrets.owm_api_key_arn
}

output "mongodb_connection_arn" {
  description = "ARN do secret da connection string MongoDB"
  value       = module.secrets.mongodb_connection_arn
}

output "lavalink_password_arn" {
  description = "ARN do secret da senha do Lavalink"
  value       = module.secrets.lavalink_password_arn
}

output "luckymonkey_api_key_arn" {
  description = "ARN do secret da API key do LuckyMonkey"
  value       = module.secrets.luckymonkey_api_key_arn
}

output "luckymonkey_jwt_signing_key_arn" {
  description = "ARN do secret da signing key JWT do LuckyMonkey"
  value       = module.secrets.luckymonkey_jwt_signing_key_arn
}
