# Optional: Terraform Automation

Builds the same protected bucket as the Console guide: Block Public Access, ACLs disabled, versioning, SSE-KMS with a customer-managed key, a hardened bucket policy, lifecycle rules, server access logging, and a least-privilege EC2 role.

```bash
cp terraform.tfvars.example terraform.tfvars   # edit bucket names
terraform init
terraform validate
terraform plan -out=s3.tfplan
terraform apply s3.tfplan
```

Not included (do these in the Console, see `../docs/STEP_BY_STEP_GUIDE.md`): CloudTrail S3 data events, Object Lock, replication, and Access Analyzer.

Use either the Console or Terraform for the same bucket names, not both.
The KMS key costs about 1 USD per month while it exists; `terraform destroy` schedules it for deletion in 7 days.
Never commit `terraform.tfvars` or state files.
