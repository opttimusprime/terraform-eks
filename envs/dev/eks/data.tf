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

data "terraform_remote_state" "k8s_workstation" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-072128243585"
    key    = "roboshop/dev/bootstrap/k8s-workstation/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

data "terraform_remote_state" "jenkins" {
  count   = var.enable_jenkins_access ? 1 : 0
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-072128243585"
    key    = "jenkins/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

# Retrieve private subnet details for AZ-specific node groups

data "aws_subnet" "private" {
  for_each = toset(
    data.terraform_remote_state.vpc.outputs.private_subnets
  )

  id = each.value
}
