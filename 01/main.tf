resource "azurerm_public_ip" "jumpbox_pip" {
  name                = "jumpbox-pip"
  location            = "southindia"
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
}

resource "azurerm_network_interface" "jumpbox_nic" {
  name                = "jumpbox-nic"
  location            = "southindia"
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main["vmss-subnet"].id # Same subnet as VMSS
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.jumpbox_pip.id
  }
}

resource "azurerm_linux_virtual_machine" "jumpbox" {
  name                = "jumpbox-admin"
  resource_group_name = azurerm_resource_group.rg.name
  location            = "southindia"
  size                = "Standard_D2s_v3"
  admin_username      = "azureuser"
  network_interface_ids = [azurerm_network_interface.jumpbox_nic.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.vmss_key.public_key_openssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  # making vm as managed identity
  identity {
    type = "SystemAssigned"
  }
}

# 1. Create the Security Group
resource "azurerm_network_security_group" "jumpbox_nsg" {
  name                = "jumpbox-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*" # Ideally, put your local IP here for security
    destination_address_prefix = "*"
  }
}

# 2. Attach it to the NIC
resource "azurerm_network_interface_security_group_association" "jumpbox_assoc" {
  network_interface_id      = azurerm_network_interface.jumpbox_nic.id
  network_security_group_id = azurerm_network_security_group.jumpbox_nsg.id
}

# provider reader access for jumpbox_vm on resource_group 
resource "azurerm_role_assignment" "jumpbox_reader" {
  scope = azurerm_resource_group.rg.id
  role_definition_name = "Reader"
  principal_id = azurerm_linux_virtual_machine.jumpbox.identity[0].principal_id
}