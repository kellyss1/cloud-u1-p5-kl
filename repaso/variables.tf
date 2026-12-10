variable "region" {
  type = string
  default = "us-east-1"
}

variable "vpc_id" {
  type = string
  default = "value"
}

variable "id_ami" {
  type = string
  default = "value"
}

variable "instance_type" {
  type = string
  default = "t3.micro"
}

variable "key_name" {
  type = string
  default = "mi-primera-llaves-kl"
}

variable "num_instancias" {
  type = number
  default = 2
}