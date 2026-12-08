resource "aws_security_group" "web" {
  name        = "${local.name_prefix}-web-sg"
  description = "Firewall da EC2 DevOps Counter (HTTP publico, SSH e Grafana restritos)"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-web-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "Acesso publico HTTP para o proxy reverso Nginx"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = toset(var.allowed_ssh_cidrs)

  security_group_id = aws_security_group.web.id
  description       = "Acesso SSH restrito aos IPs autorizados"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_ingress_rule" "grafana" {
  for_each = toset(var.allowed_grafana_cidrs)

  security_group_id = aws_security_group.web.id
  description       = "Acesso restrito ao dashboard do Grafana"
  from_port         = 3000
  to_port           = 3000
  ip_protocol       = "tcp"
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_egress_rule" "all_outbound" {
  security_group_id = aws_security_group.web.id
  description       = "Permite trafego de saida (apt, Docker Hub e GitHub)"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}