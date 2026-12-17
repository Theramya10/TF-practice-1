terraform {
  required_version = ">= 1.11.4, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.11.0, < 6.0.0"
    }
  }
}

provider "azurerm" {
  features {}
}
