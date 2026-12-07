resource "aws_security_group" "ssh_sg" {
  name        = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  description = "Security group for SSH access to EC2 instances"

  vpc_id = aws_vpc.savannah_vpc.id

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh_ingress" {
  security_group_id = aws_security_group.ssh_sg.id

  description = "Allow SSH access from the a trusted IPv4"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = var.ssh_allowed_cidr
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.ssh_sg.id

  ip_protocol = "tcp"
  description = "Allow HTTP access from the a trusted IPv4"
  from_port   = 80
  to_port     = 80
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.ssh_sg.id
  description       = "Allow all outbound IPv4 traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
