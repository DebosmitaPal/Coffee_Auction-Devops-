variable "project_name" {
  description = "Project identifier used for resource naming and tags."
  type        = string
  default     = "coffee-auction"
}

variable "environment" {
  description = "Deployment environment label (for example, production or staging)."
  type        = string
  default     = "production"
}

variable "region" {
  description = "AWS region in which to create the instance."
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type for the full-stack application and Nagios."
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "ssh_ingress_cidr" {
  description = "Trusted IPv4 CIDR allowed to SSH to the instance (for example, YOUR_IP/32)."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_ingress_cidr, 0))
    error_message = "ssh_ingress_cidr must be a valid IPv4 CIDR block (e.g. 203.0.113.10/32)."
  }
}

variable "public_key_path" {
  description = "Path to the SSH public key to install on the instance."
  type        = string
}

variable "private_key_path" {
  description = "Path to the matching SSH private key (used only in convenience outputs)."
  type        = string
  default     = "~/.ssh/coffee-auction"
}
