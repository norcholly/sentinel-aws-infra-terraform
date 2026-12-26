output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.tf_vpc.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (routed to the internet gateway)."
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets (VPC-local routing only, no NAT)."
  value       = [for s in aws_subnet.private : s.id]
}
