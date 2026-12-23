# Discover compatible add-on versions
data "aws_eks_addon_version" "compatible" {
  for_each = toset([
    "vpc-cni",
    "coredns",
    "kube-proxy",
    "eks-pod-identity-agent",
    "metrics-server"
  ])

  addon_name         = each.key
  kubernetes_version = var.eks_version
  most_recent        = false
}

# Bootstrap add-ons before creating worker nodes
resource "aws_eks_addon" "bootstrap" {
  for_each = toset([
    "eks-pod-identity-agent",
    "kube-proxy"
  ])

  cluster_name = aws_eks_cluster.main.name
  addon_name   = each.key

  addon_version = data.aws_eks_addon_version.compatible[each.key].version
}

# VPC CNI with dedicated Pod Identity role
resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.main.name
  addon_name   = "vpc-cni"

  addon_version = data.aws_eks_addon_version.compatible["vpc-cni"].version

  pod_identity_association {
    role_arn        = aws_iam_role.pod["vpc_cni"].arn
    service_account = "aws-node"
  }

  depends_on = [
    aws_eks_addon.bootstrap,
    aws_iam_role_policy_attachment.vpc_cni
  ]
}

# Add-ons requiring available worker capacity
resource "aws_eks_addon" "runtime" {
  for_each = toset([
    "coredns",
    "metrics-server"
  ])

  cluster_name = aws_eks_cluster.main.name
  addon_name   = each.key

  addon_version = data.aws_eks_addon_version.compatible[each.key].version

  configuration_values = each.key == "coredns" ? jsonencode({
    replicaCount = 1
  }) : null

  depends_on = [
    aws_eks_node_group.main
  ]
}
