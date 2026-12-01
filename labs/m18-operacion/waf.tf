# El balanceador del M9 (o del M4): ambos se llaman andina-dev-web
data "aws_lb" "web" {
  name = "${local.prefijo}-web"
}

resource "aws_wafv2_web_acl" "web" {
  name  = "${local.prefijo}-web"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "reglas-comunes-aws"
    priority = 1
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        vendor_name = "AWS"
        name        = "AWSManagedRulesCommonRuleSet"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "reglas-comunes"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "limite-por-ip"
    priority = 2
    action {
      block {}
    }
    statement {
      rate_based_statement {
        limit              = 300 # peticiones por IP en 5 minutos
        aggregate_key_type = "IP"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "limite-por-ip"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${local.prefijo}-web"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_association" "web" {
  resource_arn = data.aws_lb.web.arn
  web_acl_arn  = aws_wafv2_web_acl.web.arn
}

output "url_balanceador" {
  value = "http://${data.aws_lb.web.dns_name}"
}
