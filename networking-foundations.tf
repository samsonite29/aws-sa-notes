# #################################################################################################################
# #### This is file demostrates networking foundations in  AWS services #########
# #### Connectivity - VPC, Subnets, IGW
# #### To run this on AWS, Just remove the comments !!!
# ###################################################################################################################



# # NOTE a subnet is considered public if its route table has a direct route to an internet gateway (IGW).


# data "aws_availability_zones" "az" {}

# locals {
    
#   private_subnets = {
#    "private-az1" = { cidr_block = "10.0.16.0/20", availability_zone = data.aws_availability_zones.az.names[0] }
#    "private-az2" = { cidr_block = "10.0.32.0/20", availability_zone = data.aws_availability_zones.az.names[1] }
#  }
#  public_subnets = {
#     "public-az1" = { cidr_block = "10.0.0.0/24", availability_zone = data.aws_availability_zones.az.names[0]}
#     "public-az2" = { cidr_block = "10.0.1.0/24", availability_zone = data.aws_availability_zones.az.names[1]}
#  }
 
# }

# module "vpc" {
#   source = "./modules/vpc"
#   private_subnets = local.private_subnets
#   public_subnets = local.public_subnets
# }

# ################ Public Resources ##################

# module "public_security_group" {
#   source = "./modules/security-group"
#   sg_name = "nwt-fd"
#   vpc_id = module.vpc.vpc_id
#   ingress_ip_protocol = "tcp"
#   ingress_from_port = 22
#   ingress_to_port = 22
#   ingress_cidr = "0.0.0.0/0"
# }

# module "public_instance_launch_template" {
#   source = "./modules/launch-template"
#   template_name = "nwt-fd"
#   enable_public_ip = true
#    user_data = <<-EOF
#     #!/bin/bash
#     yum update -y
#     yum install -y httpd
#     systemctl start httpd
#     systemctl enable httpd
#     echo "<h1> From Foundations with love & $(hostname -f)</h1> with love" > /var/www/html/index.html
#   EOF
#   sg_id = module.public_security_group.security_group_id
#   subnet_id = module.vpc.public_subnet_ids[0]
# }

# module "public_instance" {
#   source = "./modules/instance"
#   launch_template_id = module.public_instance_launch_template.launch_template_id
#   launch_template_version = "1"
# }


# ################ Private Resources ##################
# ##### Further example of how public instance can access private instances using bastion host ########

# // SSH ACCESS and ACCESS INBOUND FROM PUBLIC SECURITY GROUP
# module "private_security_group" {
#   source = "./modules/security-group"
#   sg_name = "private-nwt-fd"
#   vpc_id = module.vpc.vpc_id
#   ingress_ip_protocol = "tcp"
#   ingress_from_port = 22
#   ingress_to_port = 22
#   ingress_referenced_security_group_id = module.public_security_group.security_group_id
# }

# module "private_instance_launch_template" {
#   source = "./modules/launch-template"
#   template_name = "private-nwt-fd"
#   sg_id = module.private_security_group.security_group_id
#   subnet_id = module.vpc.private_subnet_ids[0]
# }

# module "private_instance" {
#   source = "./modules/instance"
#   launch_template_id = module.private_instance_launch_template.launch_template_id
#   launch_template_version = "1"
# }
