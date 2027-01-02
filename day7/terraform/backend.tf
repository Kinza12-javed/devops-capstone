# backend.tf - Terraform ki state S3 bucket mein (alag key, Day 5 aur 6 se alag)
terraform {
  backend "s3" {
    bucket       = "kinza-tfstate-2069626479"
    key          = "day7/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
