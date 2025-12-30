terraform {
  required_version = ">= 1.2"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.2"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

locals {
  location            = "centralus"
  resource_group_name = "rg-transfer-centralus"

  sku_linux_plan = "B1"
  docker_image   = "nginx:latest"
  suffix         = random_string.suffix.result
}

resource "azurerm_resource_group" "rg" {
  name     = local.resource_group_name
  location = local.location
}

# -------------------------------------------------------
# Service Plans (uno por MS)
# -------------------------------------------------------
resource "azurerm_service_plan" "plan_apigateway" {
  name                = "plan-apigateway-centralus-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = local.sku_linux_plan
}

resource "azurerm_service_plan" "plan_transaction" {
  name                = "plan-transaction-centralus-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = local.sku_linux_plan
}

resource "azurerm_service_plan" "plan_balance" {
  name                = "plan-balance-centralus-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = local.sku_linux_plan
}

resource "azurerm_service_plan" "plan_transfer" {
  name                = "plan-transfer-centralus-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = local.sku_linux_plan
}

resource "azurerm_service_plan" "plan_notification" {
  name                = "plan-notification-centralus-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = local.sku_linux_plan
}

# -------------------------------------------------------
# Web Apps (Docker nginx)
# -------------------------------------------------------
resource "azurerm_linux_web_app" "appservice_apigateway" {
  name                = "appserv-apigateway-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan_apigateway.id

  site_config {
    always_on = false

    application_stack {
      docker_image_name = local.docker_image
    }
  }
}

resource "azurerm_linux_web_app" "appservice_transaction" {
  name                = "appserv-transaction-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan_transaction.id

  site_config {
    always_on = false

    application_stack {
      docker_image_name = local.docker_image
    }
  }
}

resource "azurerm_linux_web_app" "appservice_balance" {
  name                = "appserv-balance-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan_balance.id

  site_config {
    always_on = false

    application_stack {
      docker_image_name = local.docker_image
    }
  }
}

resource "azurerm_linux_web_app" "appservice_transfer" {
  name                = "appserv-transfer-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan_transfer.id

  site_config {
    always_on = false

    application_stack {
      docker_image_name = local.docker_image
    }
  }
}

resource "azurerm_linux_web_app" "appservice_notification" {
  name                = "appserv-notification-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan_notification.id

  site_config {
    always_on = false

    application_stack {
      docker_image_name = local.docker_image
    }
  }
}

# -------------------------------------------------------
# SQL Databases (Transaction, Balance, Transfer)
# NOTA: No dejes passwords en el código para producción.
# -------------------------------------------------------
resource "azurerm_mssql_server" "sql_server_transaction" {
  name                         = "sqlserver-transaction-${local.suffix}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "adminuser"
  administrator_login_password = "P@ssword1234!"
}

# resource "azurerm_mssql_database" "sql_database_transaction" {
#   name      = "sqldb-transaction-${local.suffix}"
#   server_id = azurerm_mssql_server.sql_server_transaction.id
#   sku_name  = "Basic"
# }

resource "azurerm_mssql_server" "sql_server_balance" {
  name                         = "sqlserver-balance-${local.suffix}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "adminuser"
  administrator_login_password = "P@ssword1234!"
}

# resource "azurerm_mssql_database" "sql_database_balance" {
#   name      = "sqldb-balance-${local.suffix}"
#   server_id = azurerm_mssql_server.sql_server_balance.id
#   sku_name  = "Basic"
# }

resource "azurerm_mssql_server" "sql_server_transfer" {
  name                         = "sqlserver-transfer-${local.suffix}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "adminuser"
  administrator_login_password = "P@ssword1234!"
}

# resource "azurerm_mssql_database" "sql_database_transfer" {
#   name      = "sqldb-transfer-${local.suffix}"
#   server_id = azurerm_mssql_server.sql_server_transfer.id
#   sku_name  = "Basic"
# }

# -------------------------------------------------------
# Cosmos DB (Notification)
# -------------------------------------------------------
resource "azurerm_cosmosdb_account" "cosmosdb_account_notification" {
  name                = "account-notification-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = azurerm_resource_group.rg.location
    failover_priority = 0
  }
}

resource "azurerm_cosmosdb_sql_database" "cosmosdb_sql_notification" {
  name                = "cosmosdb-notification-${local.suffix}"
  resource_group_name = azurerm_resource_group.rg.name
  account_name        = azurerm_cosmosdb_account.cosmosdb_account_notification.name
}

# -------------------------------------------------------
# Storage Account (requerido por Azure Functions)
# -------------------------------------------------------
resource "azurerm_storage_account" "storage_account_function" {
  name                     = "stfunc${local.suffix}" # único global, minúsculas/números
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# -------------------------------------------------------
# Azure Function (Linux) - REUSANDO un B1 existente (más barato)
# NO se crea Y1 (Dynamic) porque te fallaba en Linux.
# -------------------------------------------------------
resource "azurerm_linux_function_app" "function_app" {
  name                = "funcapp-deadletter-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Reusamos un App Service Plan ya creado (B1) para evitar EP1/Y1
  service_plan_id = azurerm_service_plan.plan_notification.id

  storage_account_name       = azurerm_storage_account.storage_account_function.name
  storage_account_access_key = azurerm_storage_account.storage_account_function.primary_access_key

  functions_extension_version = "~4"
  https_only                  = true

  site_config {
    always_on = false

    application_stack {
      node_version = "20"
    }
  }

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME = "node"
  }
}


#Azure service bus
resource "azurerm_servicebus_namespace" "servicebus_transfer" {
  name                = "servbus-transfer-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Standard"
} 

#App Insights
resource "azurerm_application_insights" "app_insights_transfer" {
  name                = "appinsights-transfer-${local.suffix}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
}


#Azure Key Vault
resource "azurerm_key_vault" "key_vault_transfer" {
  name                        = "keyvault-transfer-${local.suffix}"
  location                    = azurerm_resource_group.rg.location
  resource_group_name         = azurerm_resource_group.rg.name
  sku_name                    = "standard"
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  purge_protection_enabled    = false
  soft_delete_retention_days  = 7
}
data "azurerm_client_config" "current" {}