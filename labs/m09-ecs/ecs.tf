variable "version_imagen" {
  type        = string
  description = "Etiqueta de la imagen del catálogo en ECR"
  default     = "1.0.0"
}

data "aws_ecr_repository" "catalogo" {
  name = "${var.proyecto}/catalogo"
}

resource "aws_ecs_cluster" "this" {
  name = local.prefijo
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_cloudwatch_log_group" "catalogo" {
  name              = "/ecs/${local.prefijo}/catalogo"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "catalogo" {
  family                   = "${local.prefijo}-catalogo"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ejecucion.arn
  task_role_arn            = aws_iam_role.tarea.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name         = "catalogo"
      image        = "${data.aws_ecr_repository.catalogo.repository_url}:${var.version_imagen}"
      essential    = true
      portMappings = [{ containerPort = 8080, protocol = "tcp" }]
      environment  = [{ name = "ENTORNO", value = var.entorno }]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.catalogo.name
          awslogs-region        = data.aws_region.actual.region
          awslogs-stream-prefix = "catalogo"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "catalogo" {
  name                              = "catalogo"
  cluster                           = aws_ecs_cluster.this.id
  task_definition                   = aws_ecs_task_definition.catalogo.arn
  desired_count                     = 2
  launch_type                       = "FARGATE"
  health_check_grace_period_seconds = 30

  network_configuration {
    subnets          = data.aws_subnets.app.ids
    security_groups  = [aws_security_group.tareas.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.catalogo.arn
    container_name   = "catalogo"
    container_port   = 8080
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle {
    ignore_changes = [desired_count] # lo controla el autoescalado
  }

  depends_on = [aws_lb_listener.http]
}

resource "aws_appautoscaling_target" "catalogo" {
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.this.name}/${aws_ecs_service.catalogo.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 2
  max_capacity       = 6
}

resource "aws_appautoscaling_policy" "cpu" {
  name               = "cpu-60"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.catalogo.service_namespace
  resource_id        = aws_appautoscaling_target.catalogo.resource_id
  scalable_dimension = aws_appautoscaling_target.catalogo.scalable_dimension
  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 60
  }
}
