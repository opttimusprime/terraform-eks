
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.project}-${var.environment}-eks"
  cluster_version = "1.35"

  # EKS API endpoint
  cluster_endpoint_public_access  = false
  cluster_endpoint_private_access = true

  # Existing VPC and private subnets
  vpc_id     = data.terraform_remote_state.vpc.outputs.vpc_id
  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnets

  # Disable additional customer-managed KMS key
  create_kms_key            = false
  cluster_encryption_config = {}

  # Disable EKS control-plane CloudWatch logging
  create_cloudwatch_log_group = false
  cluster_enabled_log_types   = []

  enable_cluster_creator_admin_permissions = false

  # EKS access entries
  access_entries = merge(
    {
      k8s_workstation = {
        principal_arn = data.terraform_remote_state.k8s_workstation.outputs.k8s_workstation_role_arn

        policy_associations = {
          admin = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

            access_scope = {
              type = "cluster"
            }
          }
        }
      }
    },
    var.enable_jenkins_access ? {
      jenkins = {
        principal_arn = data.terraform_remote_state.jenkins[0].outputs.jenkins_role_arn

        policy_associations = {
          admin = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

            access_scope = {
              type = "cluster"
            }
          }
        }
      }
    } : {}
  )

  # ============================================================
  # AZ-SPECIFIC EKS MANAGED NODE GROUPS
  # ============================================================

  eks_managed_node_groups = {

    # Availability Zone A
    blue-2a = {
      min_size     = 0
      max_size     = 2
      desired_size = 1

      instance_types = ["c7i-flex.large"]
      capacity_type  = "ON_DEMAND"

      subnet_ids = [
        local.private_subnets_by_az["${var.aws_region}a"]
      ]
    }

    # Availability Zone B
    blue-2b = {
      min_size     = 0
      max_size     = 2
      desired_size = 2

      instance_types = ["c7i-flex.large"]
      capacity_type  = "ON_DEMAND"

      subnet_ids = [
        local.private_subnets_by_az["${var.aws_region}b"]
      ]
    }
  }

  # Core Kubernetes add-ons
  cluster_addons = {
    coredns    = { addon_version = "v1.13.2-eksbuild.75" }
    kube-proxy = { addon_version = "v1.35.3-eksbuild.69" }
    vpc-cni    = { addon_version = "v1.22.4-eksbuild.14" }

    metrics-server = {
      addon_version = "v0.9.1-eksbuild.4"
    }
  }

  # Cluster security group rules
  cluster_security_group_additional_rules = {
    ingress_vpc_https = {
      description = "Allow resources inside roboshop VPC to access EKS API"
      protocol    = "tcp"
      from_port   = 443
      to_port     = 443
      type        = "ingress"
      cidr_blocks = [data.terraform_remote_state.vpc.outputs.vpc_cidr]
    }

    ingress_nodes_ephemeral = {
      description                = "Allow nodes to communicate with cluster API"
      protocol                   = "tcp"
      from_port                  = 1025
      to_port                    = 65535
      type                       = "ingress"
      source_node_security_group = true
    }
  }

  # Worker node security group rules
  node_security_group_additional_rules = {
    ingress_self_all = {
      description = "Allow node-to-node communication"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true
    }

    ingress_metrics_server = {
      description                   = "Allow EKS control plane to access Metrics Server"
      protocol                      = "tcp"
      from_port                     = 10251
      to_port                       = 10251
      type                          = "ingress"
      source_cluster_security_group = true
    }
  }

  tags = local.common_tags
}
