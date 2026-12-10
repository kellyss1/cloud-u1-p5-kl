provider "aws" {
  region = var.region
}

resource "aws_security_group" "ec2_sg" {
  name = "ec2_sg"
  description = "Security Group EC2"
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "entrada_ssh" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  //Origen
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol = "-1"
  //Destino
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_instance" "ec2_instancia" {
  key_name = var.key_name
  ami = var.id_ami
  instance_type = var.instance_type
  count = var.num_instancias
  tags = {
    Name = "mi-instancia-terraform-${count.index+1}"
  }
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
}

