# GitHub Actions OIDC identity provider
resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_oidc_provider ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# GitHub Actions IAM role
resource "aws_iam_role" "github_actions" {
  name = "${local.name_prefix}-github-actions"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Federated = var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      }

      Action = "sts:AssumeRoleWithWebIdentity"

      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:SamuelYenla@83687702/aws-eks-application-deployment@1500040874:ref:refs/heads/gitops"
        }
      }
    }]
  })
}

# Repository-specific ECR permissions
resource "aws_iam_policy" "ecr_publish" {
  name        = "${local.name_prefix}-ecr-publish"
  description = "Allow CI pipelines to publish application images"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:GetDownloadUrlForLayer",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:DescribeImages"
        ]

        Resource = local.ecr_repository_arn
      }
    ]
  })
}

# Grant ECR permissions to Jenkins and GitHub Actions
resource "aws_iam_role_policy_attachment" "ecr_publish" {
  for_each = toset(["jenkins", "github"])

  role = each.key == "jenkins" ? aws_iam_role.service["jenkins"].name : aws_iam_role.github_actions.name

  policy_arn = aws_iam_policy.ecr_publish.arn
}

# Permit Jenkins to retrieve EKS cluster information
resource "aws_iam_role_policy" "jenkins_eks" {
  name = "${local.name_prefix}-jenkins-eks-access"
  role = aws_iam_role.service["jenkins"].name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect   = "Allow"
      Action   = "eks:DescribeCluster"
      Resource = local.cluster_arn
    }]
  })
}
