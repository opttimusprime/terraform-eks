data "terraform_remote_state" "eks" {
  backend = "s3"

  config = {
    bucket = var.remote_state_bucket
    key    = "roboshop/dev/eks/terraform.tfstate"
    region = var.aws_region
  }
}
