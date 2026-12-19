output "bucket_name" {
  value = aws_s3_bucket.main.id
}

output "log_bucket_name" {
  value = aws_s3_bucket.logs.id
}

output "kms_key_arn" {
  value = aws_kms_key.s3.arn
}

output "app_role_arn" {
  value = aws_iam_role.app.arn
}

output "app_instance_profile" {
  value = aws_iam_instance_profile.app.name
}
