output "id" {
  description = "S3 bucket name (id)."
  value       = aws_s3_bucket.main.id
}

output "arn" {
  description = "S3 bucket ARN."
  value       = aws_s3_bucket.main.arn
}

output "bucket_domain_name" {
  description = "Regional bucket domain name for CloudFront or direct S3 origin."
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}

output "region" {
  description = "AWS region where the bucket was created."
  value       = aws_s3_bucket.main.region
}

output "public_read_enabled" {
  description = "Whether anonymous GetObject is allowed on object keys."
  value       = var.public_read
}

output "public_object_url_prefix" {
  description = "HTTPS prefix for public object URLs when public_read is true (append object key)."
  value       = var.public_read ? "https://${aws_s3_bucket.main.bucket_regional_domain_name}/" : null
}

output "api_access_iam_user_name" {
  description = "IAM user name when api_access_iam_user_name was set."
  value       = local.create_api_access_user ? aws_iam_user.api_access[0].name : null
}

output "api_access_access_key_id" {
  description = "Access key ID for api_access IAM user (set apps/admin/backend AWS_ACCESS_KEY_ID)."
  value       = local.create_api_access_user ? aws_iam_access_key.api_access[0].id : null
}

output "api_access_secret_access_key" {
  description = "Secret access key for api_access IAM user (set AWS_SECRET_ACCESS_KEY; shown once at apply)."
  value       = local.create_api_access_user ? aws_iam_access_key.api_access[0].secret : null
  sensitive   = true
}
