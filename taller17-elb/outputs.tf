output "id_instancias" {
  description = "Id de las instancias creadas"
  value = aws_instance.instancias_ec2[*].id
}

output "ip_publica_instancias" {
  description = "IPs publicas de las instancias"
  value = aws_instance.instancias_ec2[*].public_ip
}