# Day 7: Kubernetes core on AWS (k3s)

## Goal
Run the whole todo app (database, backend, frontend) on Kubernetes on AWS, then practise update, rollback and debugging.

## What I built
- Terraform creates one EC2 server (t3.small, Ubuntu 24.04, 20 GB disk), a key pair and a security group (ports 22 and 30080). Terraform state is in S3.
- k3s (a light Kubernetes) installed on that server with one command.
- Five manifests in `day7/k8s/`: `configmap.yaml`, `secret.yaml` (not in Git), `db.yaml`, `backend.yaml`, `frontend.yaml`.
- db: 1 pod (postgres:16). backend: 3 pods (Flask, port 5000). frontend: 3 pods (nginx, port 80).
- The Service names must be exactly `db` and `backend`, because the app code uses those host names.
- The frontend Service is NodePort 30080, so the app opens at `http://SERVER-IP:30080`.

## What I practised
1. Deleted a backend pod. The Deployment created a new one with a new name (same label, so the Service still found it).
2. Rolling update: `kubectl set image` to another image tag (a commit SHA tag built by CI), then `kubectl rollout undo` to go back to `latest`. `kubectl rollout history` showed the revisions.
3. Three deliberate errors on the backend Deployment, each fixed with `kubectl rollout undo`:
   - Wrong image name -> `ImagePullBackOff`. Found with `kubectl describe pod` (Events: repository does not exist). `logs` was empty because the container never started.
   - Wrong Secret name -> `CreateContainerConfigError`. Found in Events: `secret "wrong-name" not found`.
   - Container command that exits -> `CrashLoopBackOff`. Found with `kubectl logs` (it printed `boom`).

## Debug rule
`kubectl get pods` -> `kubectl describe pod NAME` (read Events at the bottom) -> `kubectl logs NAME`.
If the pod never started, the answer is in `describe`. If it started and died, the answer is in `logs`.

## What I learned
- A tag is a label on an image in Docker Hub. CI creates the tags; Kubernetes only chooses which one to run.
- Any change to the pod template (image, command, Secret name) is an update and creates a new revision.
- During a rolling update Kubernetes may run more than 3 pods for a while.
- Without a readiness probe, a pod that crashes after one second can look `Running` for that second, so old pods can be removed too early. I will add health checks on Day 8.
- The db pod has no volume, so its data is lost if the pod is deleted.

## Cleanup
Everything was removed with `terraform destroy` (3 resources destroyed). The real `secret.yaml` is not in Git; `secret.example.yaml` shows the format.
