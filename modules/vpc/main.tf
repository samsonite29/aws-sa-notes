resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  instance_tenancy = "default"
   tags = {
    Name = "${var.vpc_name}"
  }
}

// You can have multiple CIDR block in your VPC, A primary and a secondary
# resource "aws_vpc_ipv4_cidr_block_association" "secondary_cidr" {
#   vpc_id     = aws_vpc.main.id
#   cidr_block = "10.1.0.0/16"
# }

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.vpc_name
  }
}


resource "aws_subnet" "private" {
  for_each = var.private_subnets
  vpc_id     = aws_vpc.main.id
  cidr_block = each.value.cidr_block
  availability_zone = each.value.availability_zone
  tags = {
    Name = "private-subnet-${each.key}"
  }
}


resource "aws_subnet" "public" {
  for_each = var.public_subnets
  vpc_id     = aws_vpc.main.id
  cidr_block = each.value.cidr_block
  availability_zone = each.value.availability_zone
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-${each.key}"
  }
}


resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "PublicRouteTable"
  }
}

resource "aws_route" "public_route_entry" {
  route_table_id              = aws_route_table.public_route_table.id
  // from any IP should be routed to public IGW. Send traffic to internet gateway
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.gw.id
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "PrivateRouteTable"
  }
}

resource "aws_route" "private_route_entry_nat_gw" {
  count         = var.nat_gw_id != null ? 1 : 0
  route_table_id              = aws_route_table.private_route_table.id
  // from any IP should be routed to public NAT GATEWAY(OUTBOUND FROM Private Subnet)
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = var.nat_gw_id
}


resource "aws_route_table_association" "public_route_association" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_route_table_association" "private_route_association" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_route_table.id
}
