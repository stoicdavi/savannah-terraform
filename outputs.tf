output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.savannah_vpc.id
}

output "vpc_cidr" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.savannah_vpc.cidr_block
}

output "vpc_arn" {
  description = "The ARN of the VPC"
  value       = aws_vpc.savannah_vpc.arn
}