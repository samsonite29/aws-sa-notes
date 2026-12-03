# # #################################################################################################################
# # #### This is file demostrates networking foundations in  AWS services #########
# # #### Connectivity - VPC, Subnets, NAT GW
# # #### Misc - Bastion connectivity
# # #### To run this on AWS, Just remove the comments !!!
# # ###################################################################################################################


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

# module "natgw" {
#   source = "./modules/nat"
#   name = "nwt-fd"
#   subnet_id = module.vpc.public_subnet_ids[0]
# }

# module "vpc" {
#   source = "./modules/vpc"
#   private_subnets = local.private_subnets
#   public_subnets = local.public_subnets
#   nat_gw_id = module.natgw.nat_gw_id
#   enable_nat_gateway = true
# }

# # ################ Public Resources ##################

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



# ### Create Key pair 
# ### This is allows you to ssh into a private instance via Bastion Host(public instance)

# module "nwt_key_pair" {
#   source = "./modules/key-pair"
#   algorithm = "RSA"
#   key_name = "NwtKeyPair"
# }
# # ################ Private Resources ##################

# ###### Further example of how public instance can access private instances using bastion host ########
# ### a bastion host is strictly for SSH. A kind of jump box, which you can then SSH to other instances in private subnets.####
# ### A bastion host SG must allow inbound traffic from  the internet on port 22 from restricted CIDR

# # // SSH ACCESS and ACCESS INBOUND FROM PUBLIC SECURITY GROUP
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
#   key_pair_name = module.nwt_key_pair.key_name
# }

# module "private_instance" {
#   source = "./modules/instance"
#   launch_template_id = module.private_instance_launch_template.launch_template_id
#   launch_template_version = "1"
# }
