terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.63.0"
    }
    local = {
      source = "registry.terraform.io/hashicorp/local"
    }

    tls = {
      source = "registry.terraform.io/hashicorp/tls"
    }
  }
}

provider "azurerm" {
  # Configuration options
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = "cc076e9a-89bc-4a47-86e4-09c6d0967bd8"
}