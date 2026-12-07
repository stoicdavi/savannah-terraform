resource "aws_security_group" "ssh_sg" {
  name        = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  description = "Security group for SSH access to EC2 instances"

  vpc_id = aws_vpc.savannah_vpc.id

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  }
}

resource "aws_security_group_rule" "ssh_ingress" {
  security_group_id = aws_security_group.ssh_sg.id

  description = "Allow SSH access from the a trusted IPv4"
  type        = "ingress"
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = [var.ssh_allowed_cidr]
}