terraform {
  required_version = ">= 1.11.4, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.11.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "dev"
    storage_account_name = "theramya10"
    container_name       = "theramya10"
    key                  = "terraform.tfstate.27.10.2026"

  }
}

provider "azurerm" {
  features {}

}