locals {
  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  azs = slice(
    sort(data.aws_availability_zones.available.names),
    0,
    2
  )

  # Map private subnets by Availability Zone
  private_subnets_by_az = {
    for subnet in data.aws_subnet.private :
    subnet.availability_zone => subnet.id
  }
}