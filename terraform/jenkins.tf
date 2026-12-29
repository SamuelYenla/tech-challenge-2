data "aws_ssm_parameter" "jenkins_ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/noble/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_instance" "jenkins" {
  ami           = data.aws_ssm_parameter.jenkins_ubuntu_ami.value
  instance_type = "t3.medium"

  subnet_id = [for subnet in aws_subnet.private : subnet.id][0]

  vpc_security_group_ids = [
    aws_security_group.jenkins.id
  ]

  associate_public_ip_address = false

  iam_instance_profile = aws_iam_instance_profile.jenkins.name

  user_data = templatefile(
    "${path.module}/scripts/jenkins-bootstrap.sh.tftpl",
    {
      helm_version = trimspace(file("${path.module}/scripts/jenkins-helm-version.txt"))
    }
  )

  root_block_device {
    volume_size           = 50
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name        = "tc2-dev-jenkins"
    Environment = "dev"
    Project     = "tech-challenge-2"
    Role        = "ci-cd"
  }
}

output "jenkins_instance_id" {
  value = aws_instance.jenkins.id
}

output "jenkins_private_ip" {
  value = aws_instance.jenkins.private_ip
}
