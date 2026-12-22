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
