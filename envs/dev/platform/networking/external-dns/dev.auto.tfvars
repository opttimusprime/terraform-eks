region      = "ap-southeast-2"
project     = "roboshop"
environment = "dev"

eks_state_bucket = "roboshop-tf-state-072128243585"
eks_state_key    = "roboshop/dev/eks/terraform.tfstate"

domain_name = "optimusprime.uno"
namespace   = "external-dns"

external_dns_chart_version = "1.15.0"
