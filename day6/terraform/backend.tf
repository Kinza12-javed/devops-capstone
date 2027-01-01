# State S3 mein (Day 5 wala bucket), alag key: day6/terraform.tfstate
terraform {
  backend "s3" {
    bucket       = "kinza-tfstate-2069626479"
    key          = "day6/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
