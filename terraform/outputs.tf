output "vpc_id" {
  description = "ID of the project VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value = [
    for key in ["a", "b"] :
    aws_subnet.public[key].id
  ]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value = [
    for key in ["a", "b"] :
    aws_subnet.private[key].id
  ]
}

output "availability_zones" {
  description = "Availability Zones used by the VPC"
  value = [
    for key in ["a", "b"] :
    local.network_azs[key].az
  ]
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = aws_nat_gateway.main.id
}

output "alb_security_group_id" {
  description = "Security group ID for the ALB"
  value       = aws_security_group.alb.id
}

output "jenkins_security_group_id" {
  description = "Security group ID for Jenkins"
  value       = aws_security_group.jenkins.id
}

output "eks_cluster_role_arn" {
  description = "IAM role ARN for EKS control plane"
  value       = aws_iam_role.service["control_plane"].arn
}

output "eks_node_role_arn" {
  description = "IAM role ARN for EKS worker nodes"
  value       = aws_iam_role.service["nodes"].arn
}

output "jenkins_role_arn" {
  description = "Jenkins IAM role ARN"
  value       = aws_iam_role.service["jenkins"].arn
}

output "jenkins_instance_profile_name" {
  description = "Jenkins EC2 instance profile"
  value       = aws_iam_instance_profile.jenkins.name
}

output "vpc_cni_role_arn" {
  description = "IAM role for VPC CNI"
  value       = aws_iam_role.pod["vpc_cni"].arn
}

output "load_balancer_role_arn" {
  description = "IAM role for AWS Load Balancer Controller"
  value       = aws_iam_role.pod["load_balancer"].arn
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role for Cluster Autoscaler"
  value       = aws_iam_role.pod["autoscaler"].arn
}

output "github_actions_role_arn" {
  description = "IAM role for GitHub Actions OIDC"
  value       = aws_iam_role.github_actions.arn
}

output "ecr_repository_url" {
  description = "URL of the application ECR repository"
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the application ECR repository"
  value       = aws_ecr_repository.app.arn
}

output "ecr_repository_name" {
  description = "Name of the application ECR repository"
  value       = aws_ecr_repository.app.name
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "eks_cluster_version" {
  description = "Kubernetes version"
  value       = aws_eks_cluster.main.version
}

output "eks_node_group_name" {
  description = "EKS managed node group name"
  value       = aws_eks_node_group.main.node_group_name
}

output "eks_cluster_security_group_id" {
  description = "EKS cluster security group"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "eks_node_autoscaling_group_name" {
  description = "EC2 Auto Scaling group managed by EKS"
  value       = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
}

output "application_namespace" {
  description = "Namespace for Jenkins application deployment"
  value       = var.app_namespace
}
