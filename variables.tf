variable "aws_region" {
  description = "The region where AWS resources will be created"
  type        = string
  default     = "us-east-1"

}

variable "environment" {
  description = "The environment for the resources"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "The name of the project"
  type        = string
  default     = "savannah"
}

variable "vpc_cidr" {
  description = "IPv4 cidr block for the custom vpc"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IPv4 cidr block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"

}

variable "ssh_allowed_cidr" {
  description = "The CIDR block allowed to access the instances via SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "Provide a valid IPv4 CIDR block, for example 200.0.11.10/32"
  }
}


variable "ssh_key_name" {
  description = "EC2 SSH key pair name"
  type        = string
  default     = "terraform-aws-lab-key"

}

variable "public_key_path" {
  description = "Local filesystem path to the public key file"
  type        = string
  default     = "~/.ssh/terraform-aws-lab.pub"

}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}
variable "instance_name" {
  description = "The name of the EC2 instance"
  type        = string
  default     = "savannah-instance"
}