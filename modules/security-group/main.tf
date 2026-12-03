// Security Groups Support the following services
// EC2, RDS, Aurora, ElasticCache
// ALB and NLB
// Lambda
// EKS Nodes
// VPC Interface Endpoints, EFS, ECS

// Analogy: a guest list at the door. Ingress = who's allowed in. Once someone's in, they can leave without being checked again. Egress = whether you are allowed to go out and visit someone.

locals {
  ingress_rules = {
    http = {
      enabled                      = var.enable_http
      description                  = "Allow HTTP"
      from_port                    = 80
      to_port                      = 80
      protocol                     = "tcp"
      cidr_ipv4                    = var.http_referenced_security_group_id == null ? "0.0.0.0/0" : null
      referenced_security_group_id = var.http_referenced_security_group_id
    }
    https = {
      enabled                      = var.enable_https
      description                  = "Allow HTTPS"
      from_port                    = 443
      to_port                      = 443
      protocol                     = "tcp"
      cidr_ipv4                    = var.https_referenced_security_group_id == null ? "0.0.0.0/0" : null
      referenced_security_group_id = var.https_referenced_security_group_id
    }
    ssh = {
      enabled                      = var.enable_ssh
      description                  = "Allow SSH"
      from_port                    = 22
      to_port                      = 22
      protocol                     = "tcp"
      cidr_ipv4                    = var.ssh_referenced_security_group_id == null ? "0.0.0.0/0" : null
      referenced_security_group_id = var.ssh_referenced_security_group_id
    }
  }
}

resource "aws_security_group" "this" {
  name_prefix = "${var.sg_name}-"
  description = "Security Group for ${var.sg_name}"
  vpc_id      = var.vpc_id

  timeouts {
    delete = "5m"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_ingress" {
   for_each = {
    for k, v in local.ingress_rules : k => v
    if v.enabled
  }


  security_group_id            = aws_security_group.this.id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.protocol
  cidr_ipv4                    = each.value.cidr_ipv4
  referenced_security_group_id = each.value.referenced_security_group_id

  tags = {
    Name = "ingress-${each.key}"
  }
}

resource "aws_vpc_security_group_egress_rule" "this" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = var.egress_cidr
  ip_protocol       = var.egress_ip_protocol
  from_port = var.egress_from_port
  to_port = var.egress_to_port
  referenced_security_group_id = var.egress_referenced_security_group_id
}