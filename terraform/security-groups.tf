# Application Load Balancer security group
resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb-sg"
  description = "Security group for the application load balancer"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-alb-sg"
  }
}

# Allow public HTTP requests to the ALB
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow public HTTP traffic"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Allow ALB traffic to the application
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow traffic to application pods"
  cidr_ipv4         = var.vpc_cidr
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
}

# Jenkins server security group
resource "aws_security_group" "jenkins" {
  name        = "${local.name_prefix}-jenkins-sg"
  description = "Security group for Jenkins server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-jenkins-sg"
  }
}

# Allow Jenkins outbound connectivity
resource "aws_vpc_security_group_egress_rule" "jenkins_outbound" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Allow outbound connectivity for Jenkins"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
