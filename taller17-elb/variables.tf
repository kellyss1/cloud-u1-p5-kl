variable "ami_id" {
  description = "Ami Id de la instancia"
  type = string
  default = "ami-03131b864b200af53"
}

variable "key_name" {
  description = "Nombre de Llaves"
  type = string
  default = "mi-primera-llaves-kl"
}

variable "instance_type" {
  description = "Tipo de Instancia"
  type = string
  default = "t2.medium"
}

variable "num_instancias" {
  description = "Numero de Instancias"
  type = number
  default = 3
}

variable "vcp_id" {
  description = "VCP Id"
  type = string
  default = "vpc-0856e303a983cbc0f"
}