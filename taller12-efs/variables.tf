#Region donde se desplegaran los recursos
variable "region" {
  description = "The AWS Region"
  type = string
  default = "us-east-1"
}

variable "ami_id" {
  description = "Id de la AMI"
  type = string
  default = "ami-0c230065b91270bc6"
}

variable "tipo_instancia" {
  description = "Nombre tipo instancia"
  type = string
  default = "t2.micro"
}

variable "nombre_llave" {
  description = "Nombre par de llaves"
  type = string
  default = "mi-primera-llaves-kl"
}

variable "cantidad_instancias" {
  description = "Cantidad de Instancias"
  type = number
  default = 2
}