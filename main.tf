terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "app" {
  name     = "rg-cst8918-h09-ilyas"
  location = var.location
}

resource "azurerm_kubernetes_cluster" "app" {
  name                = "aks-cst8918-h09-ilyas"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  dns_prefix          = "cst8918-h09-ilyas"

  default_node_pool {
    name                 = "default"
    node_count           = 1
    min_count            = 1
    max_count            = 3
    auto_scaling_enabled = true
    vm_size              = "Standard_B2s"
  }

  identity {
    type = "SystemAssigned"
  }
}
