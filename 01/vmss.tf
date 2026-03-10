resource "tls_private_key" "vmss_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "ssh_private_key" {
  content         = tls_private_key.vmss_key.private_key_pem
  filename        = var.ssh_key_path
  file_permission = "0600"
}


resource "azurerm_linux_virtual_machine_scale_set" "main" {
  name                = "app-vmss"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Standard_D2_v3"
  instances           = 3
  admin_username      = "azureuser"

  # zones = ["1", "2", "3"]

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.vmss_key.public_key_openssh
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "vmss-nic"
    primary = true
    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = azurerm_subnet.main["vmss-subnet"].id

      application_gateway_backend_address_pool_ids = [
        for pool in azurerm_application_gateway.main.backend_address_pool : pool.id
        if pool.name == local.backend_address_pool
      ]
    }
  }
  depends_on = [ tls_private_key.vmss_key ]
}