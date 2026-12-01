data "aws_cloudfront_cache_policy" "optimizada" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_response_headers_policy" "seguridad" {
  name = "Managed-SecurityHeadersPolicy"
}

# Permite leer el bucket solo a ESTA distribución
data "aws_iam_policy_document" "cloudfront_lee" {
  statement {
    sid       = "PermitirCloudFront"
    actions   = ["s3:GetObject"]
    resources = ["${module.tienda.arn}/*"]
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.tienda.arn]
    }
  }
}

module "tienda" {
  source                = "../../modules/bucket-seguro"
  nombre                = "${local.prefijo}-tienda-${data.aws_caller_identity.actual.account_id}"
  forzar_borrado        = true
  politicas_adicionales = [data.aws_iam_policy_document.cloudfront_lee.json]
}

resource "aws_s3_object" "index" {
  bucket       = module.tienda.id
  key          = "index.html"
  source       = "${path.module}/sitio/index.html"
  content_type = "text/html; charset=utf-8"
  etag         = filemd5("${path.module}/sitio/index.html")
}

resource "aws_cloudfront_origin_access_control" "tienda" {
  name                              = "${local.prefijo}-tienda"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "tienda" {
  enabled             = true
  comment             = "Tienda Andina"
  default_root_object = "index.html"
  price_class         = "PriceClass_100"

  origin {
    origin_id                = "s3-tienda"
    domain_name              = module.tienda.dominio_regional
    origin_access_control_id = aws_cloudfront_origin_access_control.tienda.id
  }

  default_cache_behavior {
    target_origin_id           = "s3-tienda"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.optimizada.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.seguridad.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

output "url" {
  value = "https://${aws_cloudfront_distribution.tienda.domain_name}"
}

output "distribucion_id" {
  value = aws_cloudfront_distribution.tienda.id
}
