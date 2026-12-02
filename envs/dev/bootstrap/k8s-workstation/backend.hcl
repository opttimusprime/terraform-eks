bucket         = "roboshop-tf-state-072128243585"
key            = "roboshop/dev/bootstrap/k8s-workstation/terraform.tfstate"
dynamodb_table = "roboshop-tf-lock"
region         = "ap-southeast-2"
encrypt        = true

allowed_account_ids = ["072128243585"]
