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

