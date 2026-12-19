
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

