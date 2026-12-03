variable "vpc_name" {
  type = string
  default = "Mount Gundabad"
  description = "Name of the VPC"
}

variable "nat_gw_id" {
  type = string
  description = "NAT GW Id"
  default = null
}
variable "enable_nat_gateway" {
  type    = bool
  default = false
}

variable "private_subnets" {
  type = map(object({
    cidr_block = string
    availability_zone = string
  }))
}

variable "public_subnets" {
    type = map(object({
    cidr_block = string
    availability_zone = string
  }))
}