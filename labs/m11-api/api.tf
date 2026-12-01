resource "aws_apigatewayv2_api" "tienda" {
  name          = "${local.prefijo}-api"
  protocol_type = "HTTP"
  cors_configuration {
    allow_origins = ["*"] # en producción, solo tus dominios
    allow_methods = ["GET", "POST"]
    allow_headers = ["authorization", "content-type"]
  }
}

resource "aws_apigatewayv2_authorizer" "cognito" {
  api_id           = aws_apigatewayv2_api.tienda.id
  name             = "cognito"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  jwt_configuration {
    audience = [aws_cognito_user_pool_client.app_movil.id]
    issuer   = "https://cognito-idp.${data.aws_region.actual.region}.amazonaws.com/${aws_cognito_user_pool.clientes.id}"
  }
}

resource "aws_apigatewayv2_integration" "pedidos" {
  api_id                 = aws_apigatewayv2_api.tienda.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "pedidos" {
  for_each           = toset(["GET /pedidos", "POST /pedidos"])
  api_id             = aws_apigatewayv2_api.tienda.id
  route_key          = each.key
  target             = "integrations/${aws_apigatewayv2_integration.pedidos.id}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.cognito.id
}

resource "aws_cloudwatch_log_group" "api" {
  name              = "/aws/apigateway/${local.prefijo}-api"
  retention_in_days = 7
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.tienda.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_burst_limit = 20
    throttling_rate_limit  = 10
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api.arn
    format = jsonencode({
      peticion = "$context.requestId"
      ruta     = "$context.routeKey"
      estado   = "$context.status"
      latencia = "$context.responseLatency"
      usuario  = "$context.authorizer.claims.sub"
    })
  }
}

resource "aws_lambda_permission" "api" {
  statement_id  = "PermitirApiGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.tienda.execution_arn}/*/*"
}

output "api_url" {
  value = aws_apigatewayv2_api.tienda.api_endpoint
}

output "pool_id" {
  value = aws_cognito_user_pool.clientes.id
}

output "cliente_id" {
  value = aws_cognito_user_pool_client.app_movil.id
}
