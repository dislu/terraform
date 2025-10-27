# ECR Repository
resource "aws_ecr_repository" "line_ods_test_ecr_falcon" {
  name                 = var.ecr_repository_name
  image_tag_mutability = var.ecr_image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.ecr_scan_on_push
  }

  encryption_configuration {
    encryption_type = var.ecr_encryption_type
  }

  tags = merge(var.common_tags, {
    Name = var.ecr_repository_name
  })
}

# ECR Repository Policy (optional)
resource "aws_ecr_repository_policy" "line_ods_test_ecr_falcon_policy" {
  count      = var.ecr_repository_policy != null ? 1 : 0
  repository = aws_ecr_repository.line_ods_test_ecr_falcon.name
  policy     = var.ecr_repository_policy
}

# ECR Lifecycle Policy (optional)
resource "aws_ecr_lifecycle_policy" "line_ods_test_ecr_falcon_lifecycle" {
  count      = var.ecr_lifecycle_policy != null ? 1 : 0
  repository = aws_ecr_repository.line_ods_test_ecr_falcon.name
  policy     = var.ecr_lifecycle_policy
}