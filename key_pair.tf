resource "aws_key_pair" "ssh_key" {
  key_name   = var.ssh_key_name
  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = "${var.project_name}-${var.environment}-ssh-key"
  }
}