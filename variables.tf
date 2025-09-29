# variables.tf - COPY AND PASTE THIS EXACTLY
variable "name_prefix" {
  type    = string
  default = "zopa-demo"
}

variable "ssh_key_name" {
  type    = string
  default = "demo-key"
}

variable "vpcs" {
  type = map(object({
    cidr_block    = string
    instance_type = string
    instance_role = string
  }))
  default = {
    vpc_web = {
      cidr_block    = "10.1.0.0/16"
      instance_type = "t3.micro"
      instance_role = "web-server"
    }
    vpc_app = {
      cidr_block    = "10.2.0.0/16"
      instance_type = "t3.micro"
      instance_role = "app-server"
    }
    vpc_db = {
      cidr_block    = "10.3.0.0/16"
      instance_type = "t3.micro"
      instance_role = "database"
    }
  }
}