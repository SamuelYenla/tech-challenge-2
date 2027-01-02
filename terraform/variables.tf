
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
  default     = "SamuelYenla/aws-eks-application-deployment"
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

variable "eks_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.35"
}

variable "eks_admin_cidr" {
  description = "Authorized public IPv4 address for EKS API access"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.eks_admin_cidr)) &&
      endswith(var.eks_admin_cidr, "/32")
    )

    error_message = "Provide a valid IPv4 CIDR with a /32 prefix."
  }
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.small"
}

variable "app_namespace" {
  description = "Kubernetes namespace for Jenkins application deployment"
  type        = string
  default     = "tc2-app"
}
