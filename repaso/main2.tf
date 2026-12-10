provider "aws" {
  region = var.region
}

resource "aws_security_group" "ec2_sg" {
  vpc_id = var.vpc_id
  name = "ec2_sg"
  description = "SG de EC2"
}

resource "aws_security_group" "efs_sg" {
  vpc_id = var.vpc_id
  name = "efs-sg"
  description = "SG de EFS"
}

#Reglas para EC2

resource "aws_vpc_security_group_ingress_rule" "entrada_ssh" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  #Origen
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol = "-1"
  #Destino
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_nfs_destino_efs" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #Destino
  referenced_security_group_id = aws_security_group.efs_sg.id
}

#Reglas para EFS
resource "aws_vpc_security_group_ingress_rule" "entrada_nfs_origen_ec2" {
  security_group_id = aws_security_group.efs_sg.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #Origen
  referenced_security_group_id = aws_security_group.ec2_sg.id
}

#No necesita regla de salida

resource "aws_instance" "instancias_ec2" {
  ami = var.id_ami
  key_name = var.key_name
  instance_type = var.instance_type
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  count = var.num_instancias
  tags = {
    Name = "mi-instancia-terraform-${count.index+1}"
  }
}

# Consultar subredes de tu VPC
data "aws_subnets" "vpc_efs" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
}

# 1. Crear el sistema de archivos EFS
resource "aws_efs_file_system" "mi_efs" {}

# 2. Crear el Mount Target asociando el SG del EFS
resource "aws_efs_mount_target" "mi_efs" {
  file_system_id  = aws_efs_file_system.mi_efs.id
  subnet_id       = sort(data.aws_subnets.vpc_efs.ids)[0]
  security_groups = [aws_security_group.efs_sg.id]
}


# # Pasos para montar el disco
# lsblk -f

# # 1. Crear el sistema de archivos XFS en el disco
# sudo mkfs -t xfs /dev/sdb

# # 2. Crear el directorio donde se montará el disco
# sudo mkdir -p /disco2

# # 3. Montar la unidad en el directorio creado
# sudo mount /dev/sdb /disco2

# # 4. Verificar que esté montado correctamente
# df -hT /disco2prueba" | sudo tee /disco2/prueba.txt
# cat /disco2/prueba.txt