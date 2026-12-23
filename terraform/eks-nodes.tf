# Secure EC2 launch template for EKS worker nodes
resource "aws_launch_template" "eks_nodes" {
  name                   = "${local.name_prefix}-eks-node-template"
  update_default_version = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name    = "${local.name_prefix}-eks-worker"
      Project = "Tech-Challenge-2"
    }
  }
}

# EKS managed node group
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${local.name_prefix}-workers"
  node_role_arn   = aws_iam_role.service["nodes"].arn

  subnet_ids = [
    for key in ["a", "b"] :
    aws_subnet.private[key].id
  ]

  version        = var.eks_version
  ami_type       = "AL2023_x86_64_STANDARD"
  capacity_type  = "ON_DEMAND"
  instance_types = [var.node_instance_type]

  launch_template {
    id      = aws_launch_template.eks_nodes.id
    version = tostring(aws_launch_template.eks_nodes.latest_version)
  }

  scaling_config {
    min_size     = 1
    desired_size = 1
    max_size     = 4
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    workload = "application"
  }

  lifecycle {
    ignore_changes = [
      scaling_config[0].desired_size
    ]
  }

  tags = {
    Name = "${local.name_prefix}-workers"
  }

  depends_on = [
    aws_iam_role_policy_attachment.service_managed["eks_worker"],
    aws_iam_role_policy_attachment.service_managed["ecr_pull"],
    aws_eks_addon.bootstrap,
    aws_eks_addon.vpc_cni,
    aws_route.private_nat,
    aws_route.public_internet,
    aws_route_table_association.private,
    aws_route_table_association.public
  ]
}
