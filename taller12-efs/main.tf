#Configuracion del proveedor de AWS
provider "aws" {
  region = var.region
}

#Creamos el security group para la instancia
resource "aws_security_group" "mi_security_group_efs_instancias" {
    name = "mi-security-group-terraform-efs_instancias" # nombre del security group
    description = "Security group para mi instancia de Terraform" #descripccion del sg
    vpc_id = "vpc-0856e303a983cbc0f" #Id del VPC donde se creará el sg

    # egress {
    #     from_port = 0
    #     to_port = 0
    #     protocol = "-1"
    #     cidr_blocks = ["0.0.0.0/0"]
    # }

    # #regla de salida para NFS
    # egress {
    #     from_port = 2049
    #     to_port = 2049
    #     protocol = "tcp"
    #     cidr_blocks = ["0.0.0.0/0"]
    # }
    
}

#Creamos el security group para el efs
resource "aws_security_group" "mi_security_group_efs" {
    name = "mi-security-group-terraform-efs" # nombre del security group
    description = "Security group para mi instancia de Terraform" #descripccion del sg
    vpc_id = "vpc-0856e303a983cbc0f" #Id del VPC donde se creará el sg

    # #regla de entrada para NFS
    # ingress {
    #     from_port = 2049
    #     to_port = 2049
    #     protocol = "tcp"
    #     cidr_blocks = ["0.0.0.0/0"]
    # }
    
}


#Reglas de SG Instancia EC2
#ENTRADA
resource "aws_vpc_security_group_ingress_rule" "ingress_ssh_instancias" {
  security_group_id = aws_security_group.mi_security_group_efs_instancias.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  #origen
  cidr_ipv4 = "0.0.0.0/0"
}

#SALIDA
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi_security_group_efs_instancias.id
  ip_protocol = "-1"
  #origen
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_efs" {
  security_group_id = aws_security_group.mi_security_group_efs_instancias.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #destino
  referenced_security_group_id = aws_security_group.mi_security_group_efs.id
}


#Reglas de SG EFS
#ENTRADA NFSv4.1: TCP/2049 desde el grupo de seguridad de las instancias.
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
  security_group_id = aws_security_group.mi_security_group_efs.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #origen
  referenced_security_group_id = aws_security_group.mi_security_group_efs_instancias.id
}

#NO NECESITA REGLA DE SALIDA


#Declaraciond de los recursos de AWS
resource "aws_instance" "mi_instancia_efs" {
    ami = var.ami_id
    instance_type = var.tipo_instancia
    key_name = var.nombre_llave
    count = var.cantidad_instancias
    tags = {
        Name = "mi-instancia-efs-${count.index + 1}"  #nombre de la instancia
    }
    vpc_security_group_ids = [aws_security_group.mi_security_group_efs_instancias.id]
    
}


data "aws_subnets" "vpc_efs" {
  filter {
    name   = "vpc-id"
    values = ["vpc-0856e303a983cbc0f"]
  }
}

# Sistema de archivos EFS (NFSv4.1).
resource "aws_efs_file_system" "mi_efs" {}

# Punto de montaje del EFS en la primera subred encontrada de la VPC.
resource "aws_efs_mount_target" "mi_efs" {
  file_system_id = aws_efs_file_system.mi_efs.id
  subnet_id      = sort(data.aws_subnets.vpc_efs.ids)[0]
}