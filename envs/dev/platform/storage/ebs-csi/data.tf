data "aws_availability_zones" "available" {
  state = "available"
}

data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-072128243585"
    key    = "roboshop/dev/bootstrap/vpc/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

data "terraform_remote_state" "eks" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-072128243585"
    key    = "roboshop/dev/eks/terraform.tfstate"
    region = "ap-southeast-2"
  }
}
