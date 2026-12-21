resource "azurerm_resource_group" "lab" {
  name     = "rg-nofar-tf-lab"
  location = "westeurope"

  tags = {
    owner   = "nofaraslan"
    purpose = "terraform-learning"
    }
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-nofar-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.0.0.0/16"]

  tags = {
    owner   = "nofaraslan"
    purpose = "terraform-learning"
  }
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = "snet-private-endpoints"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_storage_account" "sa" {
  name                     = "stnofartflab01"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  public_network_access    = "Disabled"

  tags = {
    owner   = "nofaraslan"
    purpose = "terraform-learning"
  }
}

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  name                = "link-vnet-nofar-lab"
  private_dns_zone_id = azurerm_private_dns_zone.blob.id
  virtual_network_id  = azurerm_virtual_network.vnet.id
}

resource "azurerm_private_endpoint" "blob" {
  name                = "pe-stnofartflab01-blob"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-blob"
    private_connection_resource_id = azurerm_storage_account.sa.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "blob-dns"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }
  tags = {
    owner   = "nofaraslan"
    purpose = "terraform-learning"
  }
}