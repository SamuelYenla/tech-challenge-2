# Allow Jenkins to communicate with the private EKS API
resource "aws_vpc_security_group_ingress_rule" "jenkins_to_eks" {
  security_group_id = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id

  referenced_security_group_id = aws_security_group.jenkins.id

  description = "Allow Jenkins access to private EKS API"

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

# Register Jenkins as an authorized EKS identity
resource "aws_eks_access_entry" "jenkins" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.service["jenkins"].arn

  type = "STANDARD"
}

# Restrict Jenkins Kubernetes permissions to the application namespace
resource "aws_eks_access_policy_association" "jenkins" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_eks_access_entry.jenkins.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"

  access_scope {
    type       = "namespace"
    namespaces = [var.app_namespace]
  }
}

# Pod Identity associations for Kubernetes controllers
resource "aws_eks_pod_identity_association" "controllers" {
  for_each = {
    for key, service_account in local.pod_service_accounts :
    key => service_account if key != "vpc_cni"
  }

  cluster_name    = aws_eks_cluster.main.name
  namespace       = "kube-system"
  service_account = each.value
  role_arn        = aws_iam_role.pod[each.key].arn

  depends_on = [
    aws_eks_addon.bootstrap,
    aws_iam_role_policy_attachment.load_balancer,
    aws_iam_role_policy.autoscaler
  ]
}
