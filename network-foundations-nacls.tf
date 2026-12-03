# # #################################################################################################################
# # #### This is file demostrates networking foundations in  AWS services #########
# # #### Connectivity - VPC, Subnets,
######## Security NACLS & Securityb
####### Compute - EC2
# # #### To run this on AWS, Just remove the comments !!!
# # ###################################################################################################################


data "aws_availability_zones" "az" {}

locals {
    
  private_subnets = {
   "private-az1" = { cidr_block = "10.0.16.0/20", availability_zone = data.aws_availability_zones.az.names[0] }
   "private-az2" = { cidr_block = "10.0.32.0/20", availability_zone = data.aws_availability_zones.az.names[1] }
 }
 public_subnets = {
    "public-az1" = { cidr_block = "10.0.0.0/24", availability_zone = data.aws_availability_zones.az.names[0]}
    "public-az2" = { cidr_block = "10.0.1.0/24", availability_zone = data.aws_availability_zones.az.names[1]}
 }
 
}

module "vpc" {
  source = "./modules/vpc"
  private_subnets = local.private_subnets
  public_subnets = local.public_subnets
}

data "aws_network_acls" "default_nacl" {
  vpc_id = module.vpc.vpc_id
  filter {
    name   = "default"
    values = ["true"]
  }
}

// remember the lower the rule_number the more power of importance it has e.g 
// rule 1 = 80
// rule 2 = 30
// 30 would be priortized
// deny http traffic coming to my subnet
# resource "aws_network_acl_rule" "http_inbound_rule" {
#   network_acl_id = data.aws_network_acls.default_nacl.ids[0]
#   rule_number    = 80
#   protocol       = "tcp"
#   rule_action    = "deny"
#   cidr_block     = "0.0.0.0/0"
#   from_port      = 80
#   to_port        = 80
# }

resource "aws_network_acl_rule" "http_inbound_rule" {
  network_acl_id = data.aws_network_acls.default_nacl.ids[0]
  rule_number    = 140
  protocol       = "tcp"
  rule_action    = "deny"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}


# ################ Public Resources ##################

module "public_security_group" {
  source = "./modules/security-group"
  sg_name = "nwt-fd"
  vpc_id = module.vpc.vpc_id
  enable_http = true
  enable_ssh = true
}

module "public_instance_launch_template" {
  source = "./modules/launch-template"
  template_name = "nwt-fd"
  enable_public_ip = true
   user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    AUTO_ID=$(cat /proc/sys/kernel/random/uuid)
    echo "<h1> From Foundations with love ID-$${AUTO_ID}  $(hostname -f)</h1> with love" > /var/www/html/index.html
  EOF
  sg_id = module.public_security_group.security_group_id
  subnet_id = module.vpc.public_subnet_ids[0]
}

module "public_instance" {
  source = "./modules/instance"
  launch_template_id = module.public_instance_launch_template.launch_template_id
  launch_template_version = "1"
}
