# State ab laptop par nahi, S3 bucket mein rahegi. use_lockfile: do log ek saath apply na karein.
terraform {
  backend "s3" {
    bucket       = "kinza-tfstate-2069626479"
    key          = "day5/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
