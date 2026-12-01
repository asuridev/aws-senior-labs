output "id" {
  value = aws_s3_bucket.this.id
}

output "arn" {
  value = aws_s3_bucket.this.arn
}

output "nombre" {
  value = aws_s3_bucket.this.bucket
}

output "dominio_regional" {
  description = "Dominio regional del bucket, usado como origen de CloudFront (M15)"
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}
