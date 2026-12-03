output "nat_gw_id" {
  description = "NAT GATEWAY ID"
  value = aws_nat_gateway.this.id
}