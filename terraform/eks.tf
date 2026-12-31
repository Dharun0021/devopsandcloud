module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "proshop-eks"
  cluster_version = "1.31"

  cluster_endpoint_public_access = true

  # Un existing proshop-vpc & private subnets reference
  vpc_id     = aws_vpc.proshop_vpc.id       # Un vpc.tf resource name-ku etha maathiri maathu
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id] # Un private subnet names

  # Managed Node Group
  eks_managed_node_groups = {
    proshop_nodes = {
      instance_types = ["t3.medium"]

      min_size     = 1
      max_size     = 3
      desired_size = 2
    }
  }

  # Un IAM user/role-ku automatic-ah cluster admin access kidaikka
  enable_cluster_creator_admin_permissions = true

  tags = {
    Environment = "dev"
    Project     = "proshop-mern"
  }
}