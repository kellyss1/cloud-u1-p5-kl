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
    user_data = <<-USERDATA
      #!/bin/bash
      
      dnf update -y
      dnf install -y httpd
      systemctl enable --now httpd
      
      # Declarar las variables
      IP=$(hostname -I)
      USUARIO=$(whoami)
      HOSTNAME=$(hostname)
      FECHA=$(date)
      
      cat > /var/www/html/index.html <<HTML
      <!DOCTYPE html>
      <html lang="es">
      <head>
      <meta charset="UTF-8">
      <title>Mi primera instancia EC2</title>
      </head>
      <body>
      <h1>Bienvenidos a AWS</h1>
      <h1>IP: $IP</h1>
      <h1>Usuario: $USUARIO</h1>
      <h1>Hostname: $HOSTNAME</h1>
      <h1>Fecha: $FECHA</h1>
      </body>
      </html>
      HTML
      USERDATA
  }


  # #Obtener subredes disponibles
  # data "aws_subnets" "vpc_subnets" {
  #   filter {
  #     name = "vcp_id"
  #     values = [var.vcp_id]
  #   }
  # }

  #Crear el ALB
  resource "aws_lb" "mi-alb" {
    name = "mi-alb-terraform"
    #false: balanceador publico
    #true: balanceador privado
    internal = false
    load_balancer_type = "application"
    ip_address_type = "ipv4"
    security_groups = [aws_security_group.sg_elb.id]
    #subnets = data.aws_subnets.vpc_subnets
    subnets = ["subnet-0a8955a939048ace5", "subnet-08a89b515e53d275c", 
              "subnet-0eaa5d301bd813f92", "subnet-050629b0693d3a911", 
              "subnet-0a11aacc9a7306179", "subnet-034f986de280f8b3f"]
  }

  #Crear target group
  resource "aws_lb_target_group" "mi-target-group" {
    name = "mi-target-group-terraform"
    port = 80
    protocol = "HTTP"
    target_type = "instance"
    #VPC donde se encuentran las instancias
    vpc_id = var.vcp_id
    load_balancing_algorithm_type = "round_robin"
    #Health check
    health_check {
      #Habilitar hc
      enabled = true
      #Protocolo health check
      protocol = "HTTP"
      port = 80
      path = "/"
      interval = 30
      timeout = 5 #Tiempo de espera para la respuestas de Health check

      healthy_threshold = 2  #Numero de respuestas para considerar la instancia saludable
      unhealthy_threshold = 2 #Numero de respuestas para considerar la instancia NO Saludable

      matcher = "200" #Codigo de respuesta HTTP exitosa
    }

    tags = {
      Name = "mi-target-group-terraform"
    }

  }

  #Asociar Instancias al Target Group
  resource "aws_alb_target_group_attachment" "mi-tg-attachment" {
    count = 3
    #Identificador ARN del TG
    target_group_arn = aws_lb_target_group.mi-target-group.arn
    target_id = aws_instance.instancias_ec2[count.index].id

    #Puerto donde se estan escuchando las instancias, mismo que el TG 
    port = 80

  }

  #Crear Listener ALB
  resource "aws_alb_listener" "mi-listener" {
    #Identificador del ARN del ALB al que se asociara el listener
    load_balancer_arn = aws_lb.mi-alb.arn
    #Puerto donde escucha el listener
    port = 80
    protocol = "HTTP"
    
    default_action {
      type = "forward" #Reenviar
      target_group_arn = aws_lb_target_group.mi-target-group.arn
    }
  }

  