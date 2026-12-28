# Frontend Docker Image Repository
resource "aws_ecr_repository" "frontend" {
  name                 = "proshop-frontend"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name    = "proshop-frontend-ecr"
    Project = "proshop"
  }
}

# Backend Docker Image Repository
resource "aws_ecr_repository" "backend" {
  name                 = "proshop-backend"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name    = "proshop-backend-ecr"
    Project = "proshop"
  }
}

# Outputs (easy-ah URL copy panna)
output "ecr_frontend_url" {
  value = aws_ecr_repository.frontend.repository_url
}

output "ecr_backend_url" {
  value = aws_ecr_repository.backend.repository_url
}