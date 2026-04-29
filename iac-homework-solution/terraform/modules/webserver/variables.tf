variable "name" {
  description = "Base name for web server resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the security group is created."
  type        = string
}

variable "subnet_id" {
  description = "Public subnet ID where the instance is created."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "owner_name" {
  description = "Name rendered in the HTML page."
  type        = string
}

variable "allowed_http_cidr" {
  description = "CIDR allowed to access HTTP."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Optional CIDR allowed to access SSH."
  type        = string
  default     = null
  nullable    = true
}

variable "key_name" {
  description = "Optional existing EC2 key pair name."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
}
