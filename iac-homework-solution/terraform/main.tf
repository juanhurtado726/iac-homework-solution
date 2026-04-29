locals {
  stack_name = "${var.project}-${var.environment}-${var.stack_id}"

  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      StackId     = var.stack_id
      Owner       = var.owner_name
      ManagedBy   = "terraform"
    },
    var.tags
  )
}

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

module "network" {
  source = "./modules/network"

  name               = local.stack_name
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = data.aws_availability_zones.available.names[0]
  tags               = local.common_tags
}

module "webserver" {
  source = "./modules/webserver"

  name              = local.stack_name
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.public_subnet_id
  ami_id            = data.aws_ami.amazon_linux_2023.id
  instance_type     = var.instance_type
  owner_name        = var.owner_name
  allowed_http_cidr = var.allowed_http_cidr
  allowed_ssh_cidr  = var.allowed_ssh_cidr
  key_name          = var.key_name
  tags              = local.common_tags
}
