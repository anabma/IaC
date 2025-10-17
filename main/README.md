# Infrastructure as Code, terraform files

## (i)
======

### .gitignore
Hide sensitive terraform variables
Ignore generated terraform variables
------

### cloud-init.yaml
Control-plane inital configuration
|- configure users
|- configure user groups
------

### dns-control-plane.tfvars
boolean storage for terraform dns creation for control-planes
------

### dns-worker.tfvas
boolean storage for terraform dns creation for worker-node
------

### dns.tf
terraform dns configuration with technitium
------

### main.tf
terraform configuration
|- variables
|- network
|- control-planes
|- generate ansible inventory from template
------

### template.tfvars
Unset terraform variables for local
