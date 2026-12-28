data "aws_region" "current" {}

resource "aws_ecs_cluster" "main" {
  name = var.project
  tags = { Name = var.project }
}

resource "aws_cloudwatch_log_group" "main" {
  name              = "/ecs/${var.project}"
  retention_in_days = 30
  tags              = { Name = "${var.project}-logs" }
}

resource "aws_cloudwatch_log_group" "lavalink" {
  name              = "/ecs/${var.project}/lavalink"
  retention_in_days = 30
  tags              = { Name = "${var.project}-lavalink-logs" }
}

resource "aws_cloudwatch_log_group" "luckymonkey" {
  name              = "/ecs/${var.project}/luckymonkey"
  retention_in_days = 30
  tags              = { Name = "${var.project}-luckymonkey-logs" }
}

resource "aws_ecs_task_definition" "main" {
  family                   = var.project
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([
    {
      name      = "bot"
      image     = "${var.bot_repository_url}:latest"
      essential = true

      environment = [
        { name = "DOTNET_ENVIRONMENT", value = "Production" },
        { name = "MONGODB_DATABASE_NAME", value = var.mongodb_database },
        { name = "COMMAND_PREFIX", value = var.command_prefix },
        { name = "TZ", value = "America/Sao_Paulo" },
        { name = "LUCKY_MONKEY_URL", value = "http://localhost:8080" },
        { name = "LUCKY_MONKEY_JWT_ISSUER", value = "LuckyMonkey" },
        { name = "LUCKY_MONKEY_JWT_AUDIENCE", value = "LuckyMonkey.Clients" },
        { name = "LAVALINK_REST_URI", value = "http://localhost:2333" },
        { name = "LAVALINK_WS_URI", value = "ws://localhost:2333/v4/websocket" },
        { name = "LAVALINK_LOCAL_AUDIO_PATH", value = "sounds" }
      ]

      secrets = [
        { name = "DISCORD_TOKEN", valueFrom = var.discord_token_arn },
        { name = "OWM_API_KEY", valueFrom = var.owm_api_key_arn },
        { name = "MONGODB_CONNECTION_STRING", valueFrom = var.mongodb_conn_arn },
        { name = "LUCKY_MONKEY_API_KEY", valueFrom = var.luckymonkey_api_key_arn },
        { name = "LUCKY_MONKEY_JWT_SIGNING_KEY", valueFrom = var.luckymonkey_jwt_signing_key_arn },
        { name = "LAVALINK_PASSWORD", valueFrom = var.lavalink_password_arn }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.main.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "ecs"
        }
      }
    },
    {
      name      = "lavalink"
      image     = "${var.lavalink_repository_url}:latest"
      essential = true

      environment = [
        { name = "JAVA_OPTS", value = "-Xms128M -Xmx256M" }
      ]

      secrets = [
        { name = "LAVALINK_SERVER_PASSWORD", valueFrom = var.lavalink_password_arn }
      ]

      portMappings = [
        { containerPort = 2333, protocol = "tcp" }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.lavalink.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "ecs"
        }
      }
    },
    {
      name      = "luckymonkey"
      image     = "${var.luckymonkey_repository_url}:latest"
      essential = true

      environment = [
        { name = "DOTNET_ENVIRONMENT", value = "Production" },
        { name = "ASPNETCORE_URLS", value = "http://+:8080" },
        { name = "LUCKY_MONKEY_JWT_ISSUER", value = "LuckyMonkey" },
        { name = "LUCKY_MONKEY_JWT_AUDIENCE", value = "LuckyMonkey.Clients" },
        { name = "TZ", value = "America/Sao_Paulo" }
      ]

      secrets = [
        { name = "LUCKY_MONKEY_API_KEY", valueFrom = var.luckymonkey_api_key_arn },
        { name = "LUCKY_MONKEY_JWT_SIGNING_KEY", valueFrom = var.luckymonkey_jwt_signing_key_arn }
      ]

      portMappings = [
        { containerPort = 8080, protocol = "tcp" }
      ]

      healthCheck = {
        command     = ["CMD-SHELL", "curl -fsS http://localhost:8080/health || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 15
      }

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.luckymonkey.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])

  tags = { Name = "${var.project}-task-def" }
}

resource "aws_ecs_service" "main" {
  name            = var.project
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.public_subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = true
  }

  tags = { Name = "${var.project}-service" }
}

output "cluster_name" { value = aws_ecs_cluster.main.name }
output "service_name" { value = aws_ecs_service.main.name }
output "task_definition_arn" { value = aws_ecs_task_definition.main.arn }
output "log_group_name" { value = aws_cloudwatch_log_group.main.name }
