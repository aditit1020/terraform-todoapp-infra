locals {
  common_tags = {
    "ManagedBy"   = "Terraform"
    "Owner"       = "TestingAppAdi"
    "Environment" = "dev"
  }
}


module "rg" {
  source      = "../../modules/azurerm_resource_group"
  rg_name     = "rg-dev-AppAdi"
  rg_location = "centralindia"
  rg_tags     = local.common_tags
}

module "acr" {
  depends_on = [module.rg]
  source     = "../../modules/azurerm_container_registry"
  acr_name   = "acr-dev-app-adi01"
  rg_name    = "rg-dev-AppAdi"
  location   = "centralindia"
  tags       = local.common_tags
}

module "sql_server" {
  depends_on      = [module.rg]
  source          = "../../modules/azurerm_sql_server"
  sql_server_name = "sql-dev-appadi"
  rg_name         = "rg-dev-AppAdi"
  location        = "centralindia"
  admin_username  = "sqlsvc_appadi"
  admin_password  = "P@ssw01rd@123"
  tags            = local.common_tags
}

module "sql_db" {
  depends_on  = [module.sql_server]
  source      = "../../modules/azurerm_sql_database"
  sql_db_name = "sqldb-dev-AppAdi"
  server_id   = module.sql_server.server_id
  max_size_gb = "2"
  tags        = local.common_tags
}

module "aks" {
  depends_on = [module.rg]
  source     = "../../modules/azurerm_kubernetes_cluster"
  aks_name   = "aks-dev-AppAdi"
  location   = "centralindia"
  rg_name    = "rg-dev-AppAdi"
  dns_prefix = "aks-dev-AppAdi"
  tags       = local.common_tags
}


module "pip" {
  depends_on = [module.rg]
  source     = "../../modules/azurerm_public_ip"
  pip_name   = "pip-dev-AppAdi"
  rg_name    = "rg-dev-AppAdi"
  location   = "centralindia"
  sku        = "Basic"
  tags       = local.common_tags
}
