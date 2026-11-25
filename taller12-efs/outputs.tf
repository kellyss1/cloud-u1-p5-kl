output "ids_instancias" {
  description = "Id de las instancias creadas"
  value = aws_instance.mi_instancia_efs_14[*].id #imprime de todos el id
}

output "cantidad_instancias" {
  description = "Cantidad de instancias creadas"
  value = length(aws_instance.mi_instancia_efs_14)

}

output "ip_publica_instancias" {
  description = "IPs publicas de las instancias creadas"
  value = aws_instance.mi_instancia_efs_14[*].public_ip
}

output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias creadas"
  value = aws_instance.mi_instancia_efs_14[*].availability_zone
}
