# Configuration Management Tools for pipeline

## (i)
======

### inventory.tmpl
Generated ansible inventory, to handle changing ips
------

### inventory.yaml (PLACEHOLDER)
Ansible inventory placeholder 
------

### playbook-argo.yaml (DEPRICATED)
Ansible argoCD specific execution

to handel automatic and manual pipeline trigger

### playbook.yaml
Ansible server configuration
------

#### (i)

##### ping_pong
 - ensure access to remote hosts

##### k3s deploy mk1
 - join server 1 to cluster

##### k3s deploy step2
 - join servers 2,3 in clustter

##### Join worker node
 - join worker node in cluster

##### k3s config
 - ensure remote access
 - get kubeconfig

 ##### install helm
 - install helm

 ##### Install SealedSecrets with Helm
 - install SealedSecrets
 - configure SealedSecrets

 ##### ArgoCD kubectl setup
 - argocd namespace
 - install argocd
 - argocd install confirmation file
 - wait for argocd deployments ready
 - install argocd command line interface
 - local port forward argocd service
 - wait for *local port forward argocd service* ready
 - generate argocd password
 - log in to argocd
 - create argocd app
 - get argocd app status 
 - sync argocd app
 - get argocd app status 



------