- From jump host to remote vmss servers
```bash
ansible all -i "10.0.2.7," -m ping --private-key ~/.ssh/id_rsa.pem --user azureuser
```


- testing apache install playbook:
```bash
 ansible-playbook -i "10.0.2.7,10.0.2.8,10.0.2.10," apache_install.yml   --private-key ~/.ssh/id_rsa.pem   --user azureuser
```

- To check the appgateway backendpool health
```bash
az network application-gateway show-backend-health --resource-group appgateway-vmss-rg --name appgateway-01
```