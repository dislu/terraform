# ECR Repository Outputs
output "ecr_repository_arn" {
  description = "ARN of the ECR repository"
  value       = aws_ecr_repository.line_ods_test_ecr_falcon.arn
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = aws_ecr_repository.line_ods_test_ecr_falcon.repository_url
}

output "ecr_repository_name" {
  description = "Name of the ECR repository"
  value       = aws_ecr_repository.line_ods_test_ecr_falcon.name
}

output "ecr_registry_id" {
  description = "Registry ID of the ECR repository"
  value       = aws_ecr_repository.line_ods_test_ecr_falcon.registry_id
}

# ECS Cluster Outputs
output "ecs_cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.main.id
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

# ECS Task Definition Outputs
output "task_definition_arn" {
  description = "ARN of the ECS task definition"
  value       = aws_ecs_task_definition.main.arn
}

output "task_definition_family" {
  description = "Family of the ECS task definition"
  value       = aws_ecs_task_definition.main.family
}

output "task_definition_revision" {
  description = "Revision of the ECS task definition"
  value       = aws_ecs_task_definition.main.revision
}

# Load Balancer Outputs (supports both existing and newly created load balancers)
output "load_balancer_arn" {
  description = "ARN of the load balancer"
  value       = local.load_balancer_arn
}

output "load_balancer_arn_suffix" {
  description = "ARN suffix of the load balancer"
  value       = local.load_balancer_arn_suffix
}

output "load_balancer_dns_name" {
  description = "DNS name of the load balancer"
  value       = local.load_balancer_dns_name
}

output "load_balancer_zone_id" {
  description = "Hosted zone ID of the load balancer"
  value       = local.load_balancer_zone_id
}

output "load_balancer_vpc_id" {
  description = "VPC ID of the load balancer"
  value       = local.load_balancer_vpc_id
}

output "load_balancer_created" {
  description = "Whether a new load balancer was created (true) or existing was used (false)"
  value       = local.create_load_balancer
}

# Target Group Outputs
output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.main.arn
}

output "target_group_arn_suffix" {
  description = "ARN suffix of the target group"
  value       = aws_lb_target_group.main.arn_suffix
}

output "target_group_name" {
  description = "Name of the target group"
  value       = aws_lb_target_group.main.name
}

# Listener Outputs
output "listener_arn" {
  description = "ARN of the load balancer listener"
  value       = aws_lb_listener.main.arn
}

output "listener_port" {
  description = "Port of the load balancer listener"
  value       = aws_lb_listener.main.port
}

output "listener_protocol" {
  description = "Protocol of the load balancer listener"
  value       = aws_lb_listener.main.protocol
}

# Target Group Attachments Outputs
output "target_group_attachments" {
  description = "Map of target group attachments"
  value       = aws_lb_target_group_attachment.main
  sensitive   = false
}

# Listener Rules Outputs
output "listener_rules" {
  description = "Map of listener rules"
  value       = aws_lb_listener_rule.main
  sensitive   = false
}

# Data Source Outputs
output "current_aws_account_id" {
  description = "Current AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "current_aws_region" {
  description = "Current AWS region"
  value       = data.aws_region.current.name
}

output "availability_zones" {
  description = "List of availability zones"
  value       = data.aws_availability_zones.available.names
}

# ===============================================================================
# ECS SERVICE OUTPUTS
# ===============================================================================

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.name
}

output "ecs_service_arn" {
  description = "ARN of the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.id
}

output "ecs_service_cluster" {
  description = "Cluster name for the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.cluster
}

output "ecs_service_desired_count" {
  description = "Desired count of tasks for the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.desired_count
}

output "ecs_service_launch_type" {
  description = "Launch type of the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.launch_type
}

output "ecs_service_platform_version" {
  description = "Platform version of the ECS service"
  value       = aws_ecs_service.line_ods_test_terraform_svc_godzooky_pg.platform_version
}

output "container_image_uri" {
  description = "Full container image URI being used"
  value       = local.ecr_repository_uri
}