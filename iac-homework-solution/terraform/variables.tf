variable "aws_region" {
  description = "AWS region where the stack will be deployed."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name used in resource names and tags."
  type        = string
  default     = "iac-homework"
}

variable "environment" {
  description = "Environment name, for example dev, qa, prod."
  type        = string
  default     = "dev"
}

variable "stack_id" {
  description = "Single dynamic value that identifies this copy of the infrastructure. Change it in a NEW Terraform Cloud workspace to create another copy without touching the previous stack. Use lowercase letters, numbers, and hyphens."
  type        = string
  default     = "student01"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.stack_id))
    error_message = "stack_id must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "owner_name" {
  description = "Your name. It is rendered in the web page and applied as a tag."
  type        = string
  default     = "Tu Nombre"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the web server."
  type        = string
  default     = "t3.micro"
}

variable "allowed_http_cidr" {
  description = "CIDR allowed to reach the web page on TCP/80. Use 0.0.0.0/0 for public internet exposure."
  type        = string
  default     = "0.0.0.0/0"
}

variable "allowed_ssh_cidr" {
  description = "Optional CIDR allowed for SSH on TCP/22. Leave null to keep SSH closed."
  type        = string
  default     = null
  nullable    = true
}

variable "key_name" {
  description = "Optional existing AWS EC2 key pair name for SSH. Leave null if SSH is not required."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Extra tags to merge with the default dynamic tags."
  type        = map(string)
  default     = {}
}
