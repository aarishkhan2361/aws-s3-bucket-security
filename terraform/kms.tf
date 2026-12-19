# Customer-managed key for S3 encryption (about 1 USD/month while it exists)
resource "aws_kms_key" "s3" {
  description             = "${var.project_name} S3 encryption key"
  enable_key_rotation     = true
  deletion_window_in_days = 7
}

resource "aws_kms_alias" "s3" {
  name          = "alias/${var.project_name}-key"
  target_key_id = aws_kms_key.s3.key_id
}
