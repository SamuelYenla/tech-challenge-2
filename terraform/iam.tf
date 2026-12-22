# Shared naming and resource identifiers
locals {
  cluster_name = "${local.name_prefix}-eks"

  cluster_arn = "arn:aws:eks:${var.aws_region}:${data.aws_caller_identity.current.account_id}:cluster/${local.cluster_name}"

  ecr_repository_arn = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.ecr_repository_name}"

  service_roles = {
    control_plane = {
      name    = "eks-control-plane"
      service = "eks.amazonaws.com"
    }

    nodes = {
      name    = "eks-nodes"
      service = "ec2.amazonaws.com"
    }

    jenkins = {
      name    = "jenkins"
      service = "ec2.amazonaws.com"
    }
  }

  managed_role_policies = {
    eks_cluster = {
      role   = "control_plane"
      policy = "AmazonEKSClusterPolicy"
    }

    eks_worker = {
      role   = "nodes"
      policy = "AmazonEKSWorkerNodePolicy"
    }

    ecr_pull = {
      role   = "nodes"
      policy = "AmazonEC2ContainerRegistryPullOnly"
    }

    jenkins_ssm = {
      role   = "jenkins"
      policy = "AmazonSSMManagedInstanceCore"
    }
  }

  pod_service_accounts = {
    vpc_cni       = "aws-node"
    load_balancer = "aws-load-balancer-controller"
    autoscaler    = "cluster-autoscaler"
  }
}

# EKS control plane, worker nodes and Jenkins IAM roles
resource "aws_iam_role" "service" {
  for_each = local.service_roles

  name = "${local.name_prefix}-${each.value.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = each.value.service
      }
    }]
  })
}

# Attach AWS-managed policies
resource "aws_iam_role_policy_attachment" "service_managed" {
  for_each = local.managed_role_policies

  role       = aws_iam_role.service[each.value.role].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.policy}"
}

# Instance profile for the future Jenkins EC2 server
resource "aws_iam_instance_profile" "jenkins" {
  name = "${local.name_prefix}-jenkins-profile"
  role = aws_iam_role.service["jenkins"].name
}

# Dedicated IAM roles for Kubernetes controllers
resource "aws_iam_role" "pod" {
  for_each = local.pod_service_accounts

  name = "${local.name_prefix}-${replace(each.key, "_", "-")}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "pods.eks.amazonaws.com"
      }

      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]

      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-arn"            = local.cluster_arn
          "aws:RequestTag/kubernetes-namespace"       = "kube-system"
          "aws:RequestTag/kubernetes-service-account" = each.value
        }
      }
    }]
  })
}

# VPC CNI networking permissions
resource "aws_iam_role_policy_attachment" "vpc_cni" {
  role       = aws_iam_role.pod["vpc_cni"].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# AWS Load Balancer Controller permissions
resource "aws_iam_policy" "load_balancer" {
  name        = "${local.name_prefix}-load-balancer-policy"
  description = "AWS Load Balancer Controller permissions"

  policy = file(
    "${path.module}/policies/aws-load-balancer-controller.json"
  )
}

resource "aws_iam_role_policy_attachment" "load_balancer" {
  role       = aws_iam_role.pod["load_balancer"].name
  policy_arn = aws_iam_policy.load_balancer.arn
}

# Cluster Autoscaler permissions
resource "aws_iam_role_policy" "autoscaler" {
  name = "${local.name_prefix}-autoscaler-policy"
  role = aws_iam_role.pod["autoscaler"].name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "autoscaling:SetDesiredCapacity",
          "autoscaling:TerminateInstanceInAutoScalingGroup"
        ]

        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:ResourceTag/k8s.io/cluster-autoscaler/enabled"               = "true"
            "aws:ResourceTag/k8s.io/cluster-autoscaler/${local.cluster_name}" = "owned"
          }
        }
      },
      {
        Effect = "Allow"

        Action = [
          "autoscaling:DescribeAutoScalingGroups",
          "autoscaling:DescribeAutoScalingInstances",
          "autoscaling:DescribeLaunchConfigurations",
          "autoscaling:DescribeScalingActivities",
          "autoscaling:DescribeTags",
          "ec2:DescribeImages",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeLaunchTemplateVersions",
          "ec2:GetInstanceTypesFromInstanceRequirements",
          "eks:DescribeNodegroup"
        ]

        Resource = "*"
      }
    ]
  })
}
