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