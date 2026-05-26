variable "name_prefix" {
  description = "Prefix used for naming module resources"
  type        = string
}

variable "vpc_id" {
  description = "Target VPC ID"
  type        = string
}

variable "subnet_id" {
  description = "Target subnet ID for EC2"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "key_name" {
  description = "Optional EC2 key pair name"
  type        = string
  default     = null
}

variable "allowed_http_cidrs" {
  description = "CIDR blocks allowed for HTTP traffic"
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.allowed_http_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Each value in allowed_http_cidrs must be a valid IPv4 CIDR block."
  }
}

variable "enable_ssh" {
  description = "Whether to enable SSH access"
  type        = bool
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed for SSH traffic"
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.allowed_ssh_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Each value in allowed_ssh_cidrs must be a valid IPv4 CIDR block."
  }
}

variable "root_volume_size" {
  description = "Root EBS size in GiB"
  type        = number
}

variable "repo_url" {
  description = "Git repository URL for app source"
  type        = string
}

variable "repo_branch" {
  description = "Git branch to deploy"
  type        = string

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
  description = "Clone path on EC2"
  type        = string
}

variable "app_rel_path" {
  description = "Relative application path inside repo"
  type        = string
}

variable "compose_version" {
  description = "Docker Compose version"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
