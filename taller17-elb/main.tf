provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "sg_ec2" {
  name = "sg_ec2"
  description = "Security Group Instancias"
  vpc_id = var.vcp_id
}

resource "aws_security_group" "sg_elb" {
  name = "sg_elb"
  description = "Security Group Elb"
  vpc_id = var.vcp_id
}

#Reglas de EC2
resource "aws_vpc_security_group_ingress_rule" "ec2_entrada_http_origen_elb" {
  security_group_id = aws_security_group.sg_ec2.id
  #Origen
  referenced_security_group_id = aws_security_group.sg_elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_vpc_security_group_ingress_rule" "ec2_entrada_ssh_origen_todo_trafico" {
  security_group_id = aws_security_group.sg_ec2.id
  #Origen
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
}

resource "aws_vpc_security_group_egress_rule" "ec2_salida_todo_trafico" {
  security_group_id = aws_security_group.sg_ec2.id
  ip_protocol = "-1"
  #Destino
  cidr_ipv4 = "0.0.0.0/0"
}

#Reglas de ELB

resource "aws_vpc_security_group_ingress_rule" "elb_entrada_http_origen_internet" {
  security_group_id = aws_security_group.sg_elb.id
  #Origen
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_vpc_security_group_egress_rule" "elb_salida_http_destino_ec2" {
  security_group_id = aws_security_group.sg_elb.id
  #Destino
  referenced_security_group_id = aws_security_group.sg_ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_instance" "instancias_ec2" {
  count = var.num_instancias
  ami = var.ami_id
  instance_type = var.instance_type
  key_name = var.key_name
  vpc_security_group_ids = [aws_security_group.sg_ec2.id]

  tags = {
    Name = "mi_instancia_${count.index +1}"
  }
}
