provider "aws" {
  region = "ca-central-1"
}

locals {
  name        = "app"
  environment = "test"
}

##-----------------------------------------------------------------------------
## VPC Module Call.
##-----------------------------------------------------------------------------
module "vpc" {
  source      = "clouddrove/vpc/aws"
  version     = "2.0.5"
  name        = local.name
  environment = local.environment
  cidr_block  = "10.0.0.0/16"
}

##-----------------------------------------------------------------------------
## Security Group Module Call.
##-----------------------------------------------------------------------------
module "security_group" {
  source              = "../.."
  name                = local.name
  environment         = local.environment
  vpc_id              = module.vpc.vpc_id
  prefix_list_enabled = true
  entry = [{
    cidr        = "10.19.0.0/16"
    description = "Application network"
  }]

  ## INGRESS Rules
  new_sg_ingress_rules = [{
    key            = "ssh-prefix-list"
    from_port      = 22
    ip_protocol    = "tcp"
    to_port        = 22
    prefix_list_id = "pl-xxxxxxxxx"
    description    = "Allow SSH traffic from the prefix list."
    }
  ]
  ## EGRESS Rules
  new_sg_egress_rules = [{
    key            = "mysql-prefix-list"
    from_port      = 3306
    ip_protocol    = "tcp"
    to_port        = 3306
    prefix_list_id = "pl-xxxxxxxxx"
    description    = "Allow MySQL/Aurora traffic to the prefix list."
    }
  ]
}
