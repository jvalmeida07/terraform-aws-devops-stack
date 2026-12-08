output "vpc_id" {
  description = "ID da VPC criada"
  value       = aws_vpc.main.id
}

output "ec2_instance_id" {
  description = "ID da instância EC2 provisionada"
  value       = aws_instance.web.id
}

output "ec2_public_ip" {
  description = "IP público da instância EC2"
  value       = aws_instance.web.public_ip
}

output "app_url" {
  description = "URL pública do dashboard DevOps Counter (Nginx)"
  value       = "http://${aws_instance.web.public_ip}"
}

output "health_url" {
  description = "Endpoint de healthcheck da aplicação"
  value       = "http://${aws_instance.web.public_ip}/health"
}

output "grafana_url" {
  description = "URL do Grafana (acessível apenas pelos IPs em allowed_grafana_cidrs)"
  value       = "http://${aws_instance.web.public_ip}:3000"
}

output "ssh_command" {
  description = "Comando SSH pronto para conectar na EC2"
  value       = "ssh ubuntu@${aws_instance.web.public_ip}"
}