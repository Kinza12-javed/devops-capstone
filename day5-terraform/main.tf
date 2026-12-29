# Root: sirf provider aur module ka call. Asli kaam modules/web-server mein hai.
terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "web" {
  source           = "./modules/web-server"
  name             = var.name
  instance_type    = var.instance_type
  public_key_path  = var.public_key_path
  allowed_ssh_cidr = var.allowed_ssh_cidr
}
