data "aws_vpc" "default" {
  count   = var.vpc_id == null ? 1 : 0
  default = true
}

data "aws_subnets" "default" {
  count = var.subnet_id == null ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [local.target_vpc_id]
  }
}

locals {
  target_vpc_id    = coalesce(var.vpc_id, try(data.aws_vpc.default[0].id, null))
  target_subnet_id = coalesce(var.subnet_id, try(sort(data.aws_subnets.default[0].ids)[0], null))
}

check "resolved_network_targets" {
  assert {
    condition     = local.target_vpc_id != null && local.target_subnet_id != null
    error_message = "Could not resolve vpc_id/subnet_id. Set explicit values for var.vpc_id and var.subnet_id."
  }
}

module "bookstore" {
  source = "./modules/bookstore_ec2"

  name_prefix        = "${var.project_name}-${var.environment}"
  vpc_id             = local.target_vpc_id
  subnet_id          = local.target_subnet_id
  instance_type      = var.instance_type
  key_name           = var.key_name
  allowed_http_cidrs = var.allowed_http_cidrs
  enable_ssh         = var.enable_ssh
  allowed_ssh_cidrs  = var.allowed_ssh_cidrs
  root_volume_size   = var.root_volume_size
  repo_url           = var.repo_url
  repo_branch        = var.repo_branch
  repo_dir           = var.repo_dir
  app_rel_path       = var.app_rel_path
  compose_version    = var.compose_version

  tags = merge(
    {
      Name = "Web Server of Bookstore"
    },
    var.common_tags
  )
}
