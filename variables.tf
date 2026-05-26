variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used in naming and tags"
  type        = string
  default     = "bookstore-api"
}

variable "environment" {
  description = "Environment name for tagging and naming"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type for bookstore API host"
  type        = string
  default     = "t2.micro"
}

variable "vpc_id" {
  description = "VPC ID to deploy into. If null, the default VPC is used"
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "Subnet ID for EC2 instance. If null, the first default subnet is used"
  type        = string
  default     = null
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH access"
  type        = string
  default     = null
}

variable "allowed_http_cidrs" {
  description = "CIDR blocks allowed to access API on port 80"
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = alltrue([for cidr in var.allowed_http_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Each value in allowed_http_cidrs must be a valid IPv4 CIDR block (for example 0.0.0.0/0 or 10.0.0.0/24)."
  }
}

variable "enable_ssh" {
  description = "Enable SSH access to the EC2 instance"
  type        = bool
  default     = false
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to access SSH when enable_ssh is true"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.allowed_ssh_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Each value in allowed_ssh_cidrs must be a valid IPv4 CIDR block (for example 203.0.113.10/32)."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 16

  validation {
    condition     = var.root_volume_size >= 8
    error_message = "root_volume_size must be at least 8 GiB."
  }
}

variable "repo_url" {
  description = "Git repository URL that contains the application"
  type        = string
  default     = "https://github.com/ondiacademy/ondia-aws-devops-azure-14.git"
}

variable "repo_branch" {
  description = "Git branch to checkout from repo_url"
  type        = string
  default     = "main"

  validation {
    condition = (
      length(var.repo_branch) >= 1 &&
      length(var.repo_branch) <= 255 &&
      can(regex("^[0-9A-Za-z._/-]+$", var.repo_branch)) &&
      !can(regex("^[-./]|[-./]$", var.repo_branch)) &&
      !strcontains(var.repo_branch, "..") &&
      !strcontains(var.repo_branch, "//") &&
      !strcontains(var.repo_branch, "@{")
    )
    error_message = "repo_branch must look like a valid Git branch name: 1-255 chars, allowed [0-9A-Za-z._/-], no leading/trailing '-', '.', '/', and no '..', '//', or '@{'."
  }
}

variable "repo_dir" {
  description = "Directory where repository will be cloned on EC2"
  type        = string
  default     = "/opt/ondia-aws-devops-azure-14"
}

variable "app_rel_path" {
  description = "Application path inside the repository"
  type        = string
  default     = "DevOps/projects/203-dockerization-bookstore-api-on-python-flask-mysql"
}

variable "compose_version" {
  description = "Docker Compose plugin version to install"
  type        = string
  default     = "v2.27.0"
}

variable "common_tags" {
  description = "Additional tags applied to all resources"
  type        = map(string)
  default     = {}
}
