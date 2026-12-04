provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-sg-ec2"
  description = "Security group para las instancias EC2"
  ingress     = []
  egress      = []
}

resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-sg-elb"
  description = "Security group para el balanceador"
  ingress     = []
  egress      = []
}

resource "aws_vpc_security_group_ingress_rule" "ec2_http_from_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_vpc_security_group_egress_rule" "ec2_outbound" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "elb_http_from_internet" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "elb_http_to_ec2" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_instance" "mi_instancia" {
  count         = 3
  ami           = "ami-0b5f645abc199e666"
  instance_type = "t3.micro"
  key_name      = "mi-segunda-llaves"

  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]

  tags = {
    Name = "mi_instancia_${count.index + 1}"
  }
}
