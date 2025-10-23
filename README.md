# Chas Academy DevOps DOE24 Examination Task Group 4

## (i)
======

### CMT
Configuration Management Tools for pipeline
------

### Docker
Docker Tools for local and pipeline
------

### keys
SSH keys for local and pipeline
------

### main
Infrastructure as Code, terraform files
------

### TOOLS
Developer Tools
------

### .gitlab-ci.yml
Gitlab pipeline

#### (i)
    stages
    - build
    - iac-init
    - iac-exec
    - cmt

##### re-run (build)
- trigger new pipeline
- cancel current pipeline

to run pipeline without changes

##### .build-utils (build)
- build server/build image

to build custom image

##### build-utils-auto (build)
on git changes to image
- run *.build-utils*

to automaticly build custom image

##### build-utils-manual (build)
on manual trigger
- run *.build-utils*

to manualy build custom image

##### build-skip (build)
on manual trigger
- skip build stage

to skip build stage, in case of build stage failure

##### tf-lint (iac-init)
- terraform linting

to check terraform validity

##### .tf-init (iac-init)
on *tf-lint* success
- set remote key
- terraform initiating

to use terraform

##### tf-validate (iac-init)
on *tf-lint* succsess
- run *.tf-init*
- validate terraform

to check terraform validity

##### tf-plan (iac-exec)
on *tf-lint* success, on *tf-validate* success
- run *.tf-init* 
- terraform plan

to apply terraform plan

##### tf-apply (iac-exec)
on *tf-lint* success, on *tf-plan* success
- run *.tf-init* 
- terraform apply

to apply terraform plan

##### tf-destroy (iac-exec)
on manual trigger, on *tf-lint* success, on *tf-validate* success
- run *.tf-init*
- terraform destroy
- terraform remote uninstall

to remove terraform plan

##### tf-destroy-terminate (iac-exec)
on *tf-destroy* success
- cancel pipeline

to efficiently cancel pipeline after terraform destroy becouse of guaranteed pipeline failure

##### .cmt-init (cmt)
- set remote keys
- set ansible variables

to ensure ansible working conditions

##### cmt-server-setup
on *tf-apply* success
- run *.cmt-init*
- ansible playbook

to run ansible

------