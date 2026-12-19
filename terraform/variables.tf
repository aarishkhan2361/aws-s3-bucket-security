variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "project_name" {
  type    = string
  default = "s3-security"
}

variable "bucket_name" {
  description = "Globally unique name for the protected data bucket."
  type        = string
}

variable "log_bucket_name" {
  description = "Globally unique name for the access-log bucket."
  type        = string
}

variable "noncurrent_version_days" {
  description = "Days before old object versions are permanently deleted."
  type        = number
  default     = 30
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete non-empty buckets (lab use only)."
  type        = bool
  default     = false
}
