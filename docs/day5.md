# Day 5: Terraform

## What I built
An EC2 server, security group and key pair on AWS (Sydney), all created with Terraform. The server installs nginx on first boot (user_data). One command created everything and one command removed it.

## Files
- main.tf: provider and the module call
- variables.tf: region, name, instance size, public key path
- outputs.tf: server IP, URL and SSH command
- backend.tf: Terraform state stored in S3 (versioning on, public access blocked, lock file)
- modules/web-server: reusable module with the key pair, security group and server

## Commands used
terraform init, fmt, validate, plan, apply, destroy, state list, init -migrate-state

## What I learned
- plan only shows changes, apply makes them, destroy removes only what is in the state.
- Remote state in S3 means Terraform still remembers my resources if my laptop is lost.
- A module holds code once; the root main.tf calls it with a module block and passes values in.
- State, .terraform and keys never go to Git (.gitignore).
