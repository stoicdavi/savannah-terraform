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

output "public_subnet_cidr" {
  description = "The CIDR block of the public subnet"
  value       = aws_subnet.public_subnet.cidr_block
}

output "public_subnet_availability_zone" {
  description = "The availability zone of the public subnet"
  value       = aws_subnet.public_subnet.availability_zone
}

output "internet_gateway_arn" {
  description = "The ARN of the internet gateway"
  value       = aws_internet_gateway.savannah_igw.arn
}