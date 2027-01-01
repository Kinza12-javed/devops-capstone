
## Day 5 (Terraform)
- sudo password failed once, then gpg asked "Overwrite?": the key file already existed, so I answered y and moved on.
- "Unable to locate credentials" from the AWS CLI: Terraform needs AWS access. I created my own IAM user (kinza-terraform) with an access key, then ran aws configure.
- After moving code into a module I got "module.web is object with no attributes": modules/web-server/outputs.tf was missing, so the module returned nothing. Recreating that file fixed it.
- Lesson: Terraform only reads the folder it runs in, and values leave a module only through its outputs.

## Day 6
- A heredoc closing EOF stuck to the next command, so main.tf got duplicated and terraform init failed. Fix: paste one block at a time and check with grep for stray EOF lines.
- Servers were left running overnight because terraform destroy was skipped. Fix: always destroy before stopping work.
