# Chas Academy DevOps DOE24 Examination Task Group 4

## (i)
======

### [CMT](CMT/README.md)
Configuration Management Tools for pipeline
------

### [Docker](Docker/README.md)
Docker Tools for local and pipeline
------

### [keys](keys/README.md)
SSH keys for local and pipeline
------

### [main](main/README.md)
Infrastructure as Code, terraform files
------

### [TOOLS](TOOLS/README.md)
Developer Tools
------

### [.gitlab-ci.yml](.gitlab-ci.yml)
Gitlab pipeline

#### (i)

##### [stages](.gitlab-ci.yml#L)
    - build
    - iac-init
    - iac-exec
    - cmt

##### [re-run (build)](.gitlab-ci.yml)
- trigger new pipeline
- cancel current pipeline

to run pipeline without changes

##### [.build-utils (build)](.gitlab-ci.yml#L)
- build server/build image

to build custom image

##### [build-utils-auto (build)](.gitlab-ci.yml#L)
on git changes to image
- run *.build-utils*

to automaticly build custom image

##### [build-utils-manual (build)](.gitlab-ci.yml#L)
on manual trigger
- run *.build-utils*

to manualy build custom image

##### [build-skip (build)](.gitlab-ci.yml#L)
on manual trigger
- skip build stage

to skip build stage, in case of build stage failure

##### [tf-lint (iac-init)](.gitlab-ci.yml#L)
- terraform linting

to check terraform validity

##### [.tf-init (iac-init)](.gitlab-ci.yml#L)
on *tf-lint* success
- set remote key
- terraform initiating

to use terraform

##### [tf-validate (iac-init)](.gitlab-ci.yml#L)
on *tf-lint* succsess
- run *.tf-init*
- validate terraform

to check terraform validity

##### [tf-plan (iac-exec)](.gitlab-ci.yml#L)
on *tf-lint* success, on *tf-validate* success
- run *.tf-init* 
- terraform plan

to apply terraform plan

##### [tf-apply (iac-exec)](.gitlab-ci.yml#L)
on *tf-lint* success, on *tf-plan* success
- run *.tf-init* 
- terraform apply

to apply terraform plan

##### [tf-destroy (iac-exec)](.gitlab-ci.yml#L)
on manual trigger, on *tf-lint* success, on *tf-validate* success
- run *.tf-init*
- terraform destroy
- terraform remote uninstall

to remove terraform plan

##### [tf-destroy-terminate (iac-exec)](.gitlab-ci.yml#L)
on *tf-destroy* success
- cancel pipeline

to efficiently cancel pipeline after terraform destroy becouse of guaranteed pipeline failure

##### [.cmt-init (cmt)](.gitlab-ci.yml#L)
- set remote keys
- set ansible variables

to ensure ansible working conditions

##### [cmt-server-setup](.gitlab-ci.yml#L)
on *tf-apply* success
- run *.cmt-init*
- ansible playbook

to run ansible

------