provider "aws" {
  region = var.region
}

# ==========================================
# 1. SECURITY GROUPS
# ==========================================
resource "aws_security_group" "ec2_sg" {
  vpc_id      = var.vpc_id
  name        = "ec2_sg"
  description = "SG de EC2"
}

resource "aws_security_group" "elb_sg" {
  vpc_id      = var.vpc_id
  name        = "elb-sg"
  description = "SG de ELB"
}

# --- Reglas EC2 ---
resource "aws_vpc_security_group_ingress_rule" "entrada_http_origen_elb" {
  security_group_id            = aws_security_group.ec2_sg.id # Corregido: apunta a ec2_sg
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.elb_sg.id
}

resource "aws_vpc_security_group_ingress_rule" "entrada_ssh" {
  security_group_id = aws_security_group.ec2_sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.ec2_sg.id # Corregido: nombre del SG
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# --- Reglas ELB ---
resource "aws_vpc_security_group_ingress_rule" "entrada_http_origen_internet" {
  security_group_id = aws_security_group.elb_sg.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "salida_http_ec2" {
  security_group_id            = aws_security_group.elb_sg.id # Corregido: sale desde elb_sg
  ip_protocol                  = "tcp"                        # Corregido: protocolo tcp
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.ec2_sg.id
}

# ==========================================
# 2. INSTANCIAS EC2 + DESPLIEGUE DE GITHUB
# ==========================================
resource "aws_instance" "instancias_ec2" {
  ami                    = var.id_ami
  key_name               = var.key_name
  instance_type          = var.instance_type
  count                  = var.num_instancias
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  tags = {
    Name = "mi_instancia_${count.index + 1}"
  }

  # Reemplaza la URL de GitHub por el repositorio que te den en el examen
  user_data = <<-USERDATA
    #!/bin/bash
    dnf update -y
    dnf install -y httpd git
    systemctl enable --now httpd

    rm -rf /var/www/html/*
    git clone https://github.com/USUARIO/REPOSITORIO.git /var/www/html/
    chown -R apache:apache /var/www/html
    chmod -R 755 /var/www/html
  USERDATA
}

# ==========================================
# 3. APPLICATION LOAD BALANCER (ALB)
# ==========================================
data "aws_subnets" "subnets" {
  filter {
    name   = "vpc-id" # Corregido: guion medio
    values = [var.vpc_id]
  }
}

resource "aws_lb" "mi-alb" {
  name               = "mi-alb-terraform"
  internal           = false # Corregido: false = público
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.elb_sg.id]
  subnets            = data.aws_subnets.subnets.ids # Corregido: atributo .ids
}

resource "aws_lb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terraform"
  port                          = 80
  protocol                      = "HTTP"
  target_type                   = "instance"
  vpc_id                        = var.vpc_id
  load_balancing_algorithm_type = "round_robin"

  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name = "mi-target-group-terraform"
  }
}

resource "aws_lb_target_group_attachment" "mi-tg-attachment" {
  count            = var.num_instancias # Corregido: usa la variable
  target_group_arn = aws_lb_target_group.mi-target-group.arn
  target_id        = aws_instance.instancias_ec2[count.index].id
  port             = 80
}

resource "aws_lb_listener" "mi-listener" {
  load_balancer_arn = aws_lb.mi-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
}


# user_data = <<-USERDATA
#     #!/bin/bash
#     dnf update -y
#     dnf install -y httpd git
#     systemctl enable --now httpd

#     rm -rf /var/www/html/*
#     git clone https://github.com/USUARIO/REPOSITORIO.git /var/www/html/
#     chown -R apache:apache /var/www/html
#     chmod -R 755 /var/www/html
#   USERDATA
  