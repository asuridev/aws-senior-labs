resource "aws_security_group" "alb" {
  name        = "${local.prefijo}-catalogo-alb"
  description = "Balanceador publico del catalogo"
  vpc_id      = data.aws_vpc.red.id
}

resource "aws_security_group" "tareas" {
  name        = "${local.prefijo}-catalogo-tareas"
  description = "Tareas de ECS del catalogo"
  vpc_id      = data.aws_vpc.red.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_a_tareas" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.tareas.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "tareas_desde_alb" {
  security_group_id            = aws_security_group.tareas.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

# Salida para descargar la imagen de ECR (por el NAT) y escribir logs
resource "aws_vpc_security_group_egress_rule" "tareas_salida" {
  security_group_id = aws_security_group.tareas.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Mismo nombre que en el M4: el M18 lo busca así para asociarle el WAF
resource "aws_lb" "web" {
  name               = "${local.prefijo}-web"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = data.aws_subnets.publicas.ids
}

resource "aws_lb_target_group" "catalogo" {
  name                 = "${local.prefijo}-catalogo"
  port                 = 8080
  protocol             = "HTTP"
  vpc_id               = data.aws_vpc.red.id
  target_type          = "ip" # Fargate registra IP de tareas, no instancias
  deregistration_delay = 30
  health_check {
    path     = "/health"
    interval = 15
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.catalogo.arn
  }
}

output "url" {
  value = "http://${aws_lb.web.dns_name}"
}
