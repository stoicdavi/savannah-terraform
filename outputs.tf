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


output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public_rt.id
}

output "public_internet_route_destination" {
  description = "Destination CIDR of the internet route"
  value       = aws_route.public_route.destination_cidr_block
}

output "public_route_table_association_id" {
  description = "ID of the public subnet route table association"
  value       = aws_route_table_association.public_rt_assoc.id
}

output "ssh_security_group_id" {
  description = "The ID of the SSH security group"
  value       = aws_security_group.ssh_sg.id
}

output "ssh_security_group_name" {
  description = "The name of the SSH security group"
  value       = aws_security_group.ssh_sg.name
}

output "ssh_ingress_rule_id" {
  description = "The ID of the SSH ingress rule"
  value       = aws_vpc_security_group_ingress_rule.ssh_ingress.id
}

output "http_ingress_rule_id" {
  description = "The ID of the HTTP ingress rule"
  value       = aws_vpc_security_group_ingress_rule.http.id
}


output "ec2_ssh_key_pair_name" {
  description = "The name of the EC2 SSH key pair"
  value       = aws_key_pair.ssh_key.key_name
}

output "ec2_key_pair_fingerprint" {
  description = "The fingerprint of the EC2 SSH key pair"
  value       = aws_key_pair.ssh_key.fingerprint
}

output "ec2_instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.web-server.id
}

output "ec2_instance_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.web-server.public_ip
}

output "web_application_url" {
  description = "The URL of the web application"
  value       = "http://${aws_instance.web-server.public_ip}"
}