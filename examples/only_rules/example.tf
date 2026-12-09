provider "aws" {
  region = "ca-central-1"
}

locals {
  name        = "app"
  environment = "test"
}

##-----------------------------------------------------------------------------
## Security Group Rules Module Call.
##-----------------------------------------------------------------------------
module "security_group_rules" {
  source = "../.."

  name        = local.name
  environment = local.environment

  vpc_id         = "vpc-xxxxxxxxx"
  new_sg         = false
  existing_sg_id = "sg-xxxxxxxxx"

  ## INGRESS Rules
  existing_sg_ingress_rules = [
    {
      key         = "allow-all"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow all traffic from anywhere."
    },
    {
      key         = "allow-icmp"
      ip_protocol = "icmp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow ICMP traffic from anywhere."
    },
    {
      key         = "ssh"
      from_port   = 22
      to_port     = 22
      ip_protocol = "tcp"
      cidr_ipv4   = "172.16.0.0/16"
      description = "Allow TCP 22 traffic from 172.16.0.0/16."
    },
    {
      key         = "wireguard"
      from_port   = 51820
      to_port     = 51820
      ip_protocol = "udp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow UDP 51820 traffic from anywhere."
    },
    {
      key         = "mysql"
      from_port   = 3306
      to_port     = 3306
      ip_protocol = "tcp"
      cidr_ipv4   = "172.16.0.0/16"
      description = "Allow MySQL traffic from 172.16.0.0/16."
    },
    {
      key                          = "redis-source-sg"
      from_port                    = 6379
      to_port                      = 6379
      ip_protocol                  = "tcp"
      referenced_security_group_id = "sg-xxxxxx"
      description                  = "Allow Redis traffic from sg-xxxxxx."
    },
    {
      key                          = "mongodb-source-sg"
      from_port                    = 27017
      to_port                      = 27017
      ip_protocol                  = "tcp"
      referenced_security_group_id = "sg-xxxxxxxxx"
      description                  = "Allow MongoDB traffic from sg-xxxxxxxxx."
    },
  ]

  ## EGRESS Rules
  existing_sg_egress_rules = [
    {
      key         = "ssh"
      from_port   = 22
      ip_protocol = "tcp"
      to_port     = 22
      cidr_ipv4   = "10.9.0.0/16"
      description = "Allow SSH outbound traffic."
    },
    {
      key         = "mongodb"
      from_port   = 27017
      ip_protocol = "tcp"
      to_port     = 27017
      cidr_ipv4   = "10.9.0.0/16"
      description = "Allow MongoDB outbound traffic."
    },
    {
      key                          = "ssh-source-sg"
      from_port                    = 22
      ip_protocol                  = "tcp"
      to_port                      = 22
      referenced_security_group_id = "sg-xxxxxxxxx"
      description                  = "Allow SSH outbound traffic to a source security group."
    }
  ]
}