resource "aws_security_group" "ssh_sg" {
  name        = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  description = "Security group for SSH access to EC2 instances"

  vpc_id = aws_vpc.savannah_vpc.id

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-ssh-sg"
  }
}