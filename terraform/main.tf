
# Verify the AWS identity used by Terraform
data "aws_caller_identity" "current" {}

output "aws_account_id" {
  description = "Authenticated AWS account"
  value       = data.aws_caller_identity.current.account_id
  sensitive   = true
}

output "aws_region" {
  description = "Configured AWS deployment region"
  value       = var.aws_region
}

