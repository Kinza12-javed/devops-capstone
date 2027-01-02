
## Day 5 (Terraform)
- sudo password failed once, then gpg asked "Overwrite?": the key file already existed, so I answered y and moved on.
- "Unable to locate credentials" from the AWS CLI: Terraform needs AWS access. I created my own IAM user (kinza-terraform) with an access key, then ran aws configure.
- After moving code into a module I got "module.web is object with no attributes": modules/web-server/outputs.tf was missing, so the module returned nothing. Recreating that file fixed it.
- Lesson: Terraform only reads the folder it runs in, and values leave a module only through its outputs.

## Day 6
- A heredoc closing EOF stuck to the next command, so main.tf got duplicated and terraform init failed. Fix: paste one block at a time and check with grep for stray EOF lines.
- Servers were left running overnight because terraform destroy was skipped. Fix: always destroy before stopping work.

## Day 7: Kubernetes on AWS (k3s)
- Ran `kubectl` in a new SSH login without `KUBECONFIG` -> `permission denied` on `/etc/rancher/k3s/k3s.yaml` (root-only file). Fix: copy it to `~/.kube/config`, `chown` to the normal user, export `KUBECONFIG`.
- First manifest design assumed one app. The app has three parts (db, backend, frontend), so I redid the files. The Service names must match the host names in the code (`db`, `backend`).
- Tried `cd ~/devops-capstone/...` and `terraform destroy` inside the SSH session. Those exist only on the laptop. Lesson: check the prompt (`jawed@...` is the laptop, `ubuntu@ip-...` is the server) before typing a command.
- Pasted prompt text together with commands, which gave harmless `command not found` errors. Copy only the command lines.
- Deliberate crash test: the new pods looked `Running` for one second, so Kubernetes removed two old pods before the new ones failed. A readiness probe would prevent this.
