# Day 6: Ansible and AWS networking

Terraform builds the outside of the servers: a custom VPC (10.20.0.0/16), an internet gateway, two public subnets in two availability zones, a route table, a security group and two EC2 servers.
Ansible configures the inside of the servers over SSH: it installs nginx and puts a page on each server. Running the playbook twice gives changed=0 the second time (idempotent).
An application load balancer shared requests between web1 and web2. It was created, tested and deleted in the same session, because it costs money per hour.
Everything was removed with terraform destroy and checked with the AWS CLI.
