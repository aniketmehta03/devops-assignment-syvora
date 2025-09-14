terraform {
  backend "s3" {
    bucket = "node-api-terraform-state"
    key    = "eks/terraform.tfstate"
    region = "ap-south-1"
  }
}
