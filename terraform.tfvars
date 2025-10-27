# Example Terraform variables file
# Copy this to terraform.tfvars and modify values as needed

# General Configuration
aws_region    = "ap-southeast-1"
environment   = "test"
project_name  = "Line_ODS"

# Common tags for all resources (From Godzooky CloudFormation)
common_tags = {
  Custom1 = "Line_ODS"      # Matches Godzooky template
  Environment = "test"
  Project = "Line_ODS"
}

# Network Configuration (From Godzooky CloudFormation)
vpc_id = "vpc-0b88dda600c223bdf"  # Matches Godzooky template
subnets = [
  "subnet-0e53e442df727cbfc",  # Order from Godzooky template
  "subnet-0a14418400b64187d", 
  "subnet-000f0efad1bf894c0"
]
security_groups = ["sg-0b8f188e90955d51f"]

# ECR Configuration
ecr_repository_name         = "line_ods_test_terraform"
ecr_image_tag_mutability   = "MUTABLE"
ecr_scan_on_push          = false
ecr_encryption_type       = "AES256"

# ECS Task Definition Configuration (Fargate)
task_family           = "line_ods_test_task_terraform"
task_role_arn        = "arn:aws:iam::276025912804:role/ecsTaskExecutionRole"
execution_role_arn   = "arn:aws:iam::276025912804:role/ecsTaskExecutionRole"
network_mode         = "awsvpc"  # Required for Fargate
requires_compatibilities = ["FARGATE"]  # Changed from EC2 to FARGATE
task_cpu            = "512"   # Valid Fargate CPU value
task_memory         = "1024"  # Valid Fargate memory value

# Container Configuration (Customized for Terraform)
container_name      = "line_ods_test_terraform_cnr_godzooky_pg"  # Matching ECS service container name
# Image URI is dynamically constructed using local.ecr_repository_uri in ecs.tf
container_cpu       = 256
container_memory    = 512
container_essential = true

# Port Mappings (From Godzooky CloudFormation - Java application on port 25005)
port_mappings = [
  {
    containerPort     = 25005  # From Godzooky template - Java application port
    # hostPort not specified for Fargate (auto-assigned)
    protocol         = "tcp"
    name             = "godzooky-app"
    appProtocol      = "http"
  }
]

# Environment Variables
environment_variables = [
  {
    name  = "ENV"
    value = "test"
  },
  {
    name  = "LOG_LEVEL"
    value = "INFO"
  }
]

# Volumes
volumes = []

# Placement Constraints
placement_constraints = []

# Load Balancer Configuration
load_balancer_name     = "Line-ODS-TEST-terraform"
load_balancer_type     = "network"
load_balancer_scheme   = "internal"
ip_address_type        = "ipv4"
enable_deletion_protection = false
enable_cross_zone_load_balancing = false

# Target Group Configuration (From Godzooky CloudFormation)
target_group_name              = "Line-ODS-TEST-TG-terraform"
target_group_port              = 25005  # From Godzooky template - Java application port
target_group_protocol          = "TCP"
target_type                    = "ip"
target_group_ip_address_type   = "ipv4"

# Health Check Configuration (From Godzooky CloudFormation)
health_check_enabled             = true
healthy_threshold_count          = 5
unhealthy_threshold_count        = 2
health_check_timeout_seconds     = 10
health_check_interval_seconds    = 30
health_check_port               = "25005"  # From Godzooky template - specific port
health_check_protocol           = "TCP"

# Listener Configuration
listener_port     = 80
listener_protocol = "TCP"

# Additional Listeners (if needed)
additional_listeners = {}

# Runtime Platform Configuration (Fargate)
runtime_platform = {
  cpu_architecture        = "X86_64"
  operating_system_family = "LINUX"
}

# Optional Log Configuration
# log_configuration = {
#   log_driver = "awslogs"
#   options = {
#     "awslogs-group"         = "/aws/ecs/line-ods-test"
#     "awslogs-region"        = "ap-southeast-1"
#     "awslogs-stream-prefix" = "ecs"
#   }
#   secret_options = []
# }

# ECS Cluster & Service Configuration (Terraform Customized)
ecs_cluster_name                = "line_ods_terraform"  # Customized for Terraform
ecs_service_name               = "line_ods_test_svc_godzooky"  # From Godzooky template
health_check_grace_period      = 300  # From Godzooky template
desired_count                  = 1     # From Godzooky template
assign_public_ip              = false  # From Godzooky template (DISABLED)
enable_ecs_managed_tags       = false  # From Godzooky template
platform_version              = "LATEST"  # From Godzooky template

# ECS Cluster Configuration
cluster_settings = [
  {
    name  = "containerInsights"
    value = "enabled"
  }
]

# Deployment Configuration (From Godzooky CloudFormation)
maximum_percent               = 200   # From Godzooky template
minimum_healthy_percent       = 100   # From Godzooky template
deployment_circuit_breaker    = true  # From Godzooky template
circuit_breaker_rollback      = true  # From Godzooky template

# Target Group Attachments (for manual target registration)
target_group_attachments = {}
# Example:
# target_group_attachments = {
#   "instance1" = {
#     target_id = "i-1234567890abcdef0"
#     port      = 8080
#   }
#   "ip1" = {
#     target_id        = "10.0.1.100"
#     port             = 8080
#     availability_zone = "ap-southeast-1a"
#   }
# }

# Listener Rules (for advanced routing)
listener_rules = {}

# ===============================================================================
# ECS SERVICE CONFIGURATION (From Godzooky Service Definition)
# ===============================================================================

# Service Configuration (Based on line_ods_test_svc_godzooky_pg_defintion.json)
service_desired_count           = 1              # From JSON: desiredCount
service_platform_version        = "1.4.0"       # From JSON: platformVersion  
service_assign_public_ip        = false         # From JSON: assignPublicIp = "DISABLED"

# Deployment Configuration (From JSON: deploymentConfiguration)
deployment_circuit_breaker_enable    = true     # From JSON: enable = true
deployment_circuit_breaker_rollback  = true     # From JSON: rollback = true
deployment_maximum_percent           = 200      # From JSON: maximumPercent
deployment_minimum_healthy_percent   = 0       # From JSON: minimumHealthyPercent

# Health Check Configuration (From JSON)
health_check_grace_period_seconds = 250        # From JSON: healthCheckGracePeriodSeconds

# Service Management Settings (From JSON)
scheduling_strategy         = "REPLICA"        # From JSON: schedulingStrategy
deployment_controller_type  = "ECS"           # From JSON: deploymentController.type
propagate_tags             = "NONE"          # From JSON: propagateTags
enable_execute_command     = false           # From JSON: enableExecuteCommand

# Service Tags (From JSON tags array)
service_tags = {
  Custom1     = "Line_ODS"                   # From JSON: tags.Custom1
  Application = "Godzooky"
  Database    = "PostgreSQL"
  Environment = "Test"
  ManagedBy   = "Terraform"
}