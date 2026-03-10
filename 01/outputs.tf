output "jumpbox_public_ip" {
  value = azurerm_public_ip.appgw_pip.ip_address
  description = "The Static Public IP of the Jumpbox for SSH/Ansible access."
}