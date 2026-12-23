
variable "aws_region" {
  description = "AWS region for project resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project naming prefix"
  type        = string
  default     = "tc2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ecr_repository_name" {
  description = "Name of the application ECR repository"
  type        = string
  default     = "tc2-hello-world"
}

variable "github_repository" {
  description = "GitHub repository authorized for AWS OIDC"
  type        = string
  default     = "SamuelYenla/tech-challenge-2"
}

variable "create_github_oidc_provider" {
  description = "Create a GitHub OIDC provider if one does not exist"
  type        = bool
  default     = false
}

variable "manage_ecr_registry_scanning" {
  description = "Manage ECR registry scanning configuration"
  type        = bool
  default     = true
}
