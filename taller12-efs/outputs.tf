output "ids_instancias" {
  description = "Id de las instancias creadas"
  value = aws_instance.mi_instancia_efs[*].id #imprime de todos el id
}

output "cantidad_instancias" {
  description = "Cantidad de instancias creadas"
  value = length(aws_instance.mi_instancia_efs)

}

output "ip_publica_instancias" {
  description = "IPs publicas de las instancias creadas"
  value = aws_instance.mi_instancia_efs[*].public_ip
}

output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias creadas"
  value = aws_instance.mi_instancia_efs[*].availability_zone
}

output "id_mount_target_efs" {
  description = "Id del mount target de EFS"
  value       = aws_efs_mount_target.mi_efs.id
}