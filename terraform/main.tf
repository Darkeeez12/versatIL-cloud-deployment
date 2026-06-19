resource "azurerm_resource_group" "versatil" {
  name     = "versatil-rg"
  location = "Southeast Asia"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "versatil-vnet"
  address_space       = ["10.0.0.0/12"]
  location            = azurerm_resource_group.versatil.location
  resource_group_name = azurerm_resource_group.versatil.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "versatil-subnet"
  resource_group_name  = azurerm_resource_group.versatil.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.10.0.0/16"]
}

resource "azurerm_container_registry" "acr" {
  name                = "2702360145versatilacr"
  resource_group_name = azurerm_resource_group.versatil.name
  location            = azurerm_resource_group.versatil.location
  sku                 = "Basic"
  admin_enabled       = false
}

resource "azurerm_kubernetes_cluster" "versatil-aks" {
  name                = "versatil-aks"
  location            = azurerm_resource_group.versatil.location
  resource_group_name = azurerm_resource_group.versatil.name
  dns_prefix          = "versatilaks"

  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_D2_v3"
    vnet_subnet_id = azurerm_subnet.subnet.id
    auto_scaling_enabled = true
    min_count = 1
    max_count = 3
    zones = ["1", "3"]
  }

  identity {
    type = "SystemAssigned"
  }

    network_profile {
      network_plugin = "kubenet"
      load_balancer_sku = "standard"
    }
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.versatil-aks.kube_config[0].client_certificate
  sensitive = true
}

output "kube_config" {
  value = azurerm_kubernetes_cluster.versatil-aks.kube_config_raw
  sensitive = true
}

resource "azurerm_role_assignment" "acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.versatil-aks.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}