variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))

  default = {
    appgw-subnet = {
      address_prefixes = ["10.0.1.0/24"]
    }
    vmss-subnet = {
      address_prefixes = ["10.0.2.0/24"]
    }
    db-subnet = {
      address_prefixes = ["10.0.3.0/24"]
    }
  }
}


variable "ssh_key_path" {
  default     = "./id_rsa.pem"
  description = "Path to save ssh private key"
  type        = string
}
