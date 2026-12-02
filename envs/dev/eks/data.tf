data "aws_availability_zones" "available" {
  state = "available"
}

data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-optimusprime"
    key    = "roboshop/dev/bootstrap/vpc/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

data "terraform_remote_state" "k8s_workstation" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-optimusprime"
    key    = "roboshop/dev/bootstrap/k8s-workstation/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

data "terraform_remote_state" "jenkins" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-optimusprime"
    key    = "jenkins/terraform.tfstate"
    region = "ap-southeast-2"
  }
}
