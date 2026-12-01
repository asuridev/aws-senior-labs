resource "aws_cognito_user_pool" "clientes" {
  name                     = "${local.prefijo}-clientes"
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length    = 12
    require_lowercase = true
    require_uppercase = true
    require_numbers   = true
    require_symbols   = false
  }
}

# USER_PASSWORD_AUTH permite probar desde la terminal.
# Una app real usaría el flujo SRP o la página de inicio de sesión de Cognito.
resource "aws_cognito_user_pool_client" "app_movil" {
  name                = "app-movil"
  user_pool_id        = aws_cognito_user_pool.clientes.id
  generate_secret     = false
  explicit_auth_flows = ["ALLOW_USER_PASSWORD_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]
}
