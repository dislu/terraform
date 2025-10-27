# General Variables
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "test"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "Line_ODS"
}

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Custom1 = "Line_ODS"
  }
}

# VPC Variables
variable "vpc_id" {
  description = "VPC ID"
  type        = string
  default     = "vpc-0b88dda600c223bdf"
}

variable "subnets" {
  description = "List of subnet IDs"
  type        = list(string)
  default = [
    "subnet-0e53e442df727cbfc",
    "subnet-000f0efad1bf894c0",
    "subnet-0a14418400b64187d"
  ]
}

variable "security_groups" {
  description = "List of security group IDs"
  type        = list(string)
  default     = ["sg-0b8f188e90955d51f"]
}

# ECR Variables
variable "ecr_repository_name" {
  description = "Name of the ECR repository"
  type        = string
  default     = "line_ods_test_terraform"
}

variable "ecr_image_tag_mutability" {
  description = "Image tag mutability setting for ECR repository"
  type        = string
  default     = "MUTABLE"
  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.ecr_image_tag_mutability)
    error_message = "ECR image tag mutability must be either MUTABLE or IMMUTABLE."
  }
}

variable "ecr_scan_on_push" {
  description = "Enable image scanning on push"
  type        = bool
  default     = false
}

variable "ecr_encryption_type" {
  description = "Encryption type for ECR repository"
  type        = string
  default     = "AES256"
  validation {
    condition     = contains(["AES256", "KMS"], var.ecr_encryption_type)
    error_message = "ECR encryption type must be either AES256 or KMS."
  }
}

variable "ecr_repository_policy" {
  description = "ECR repository policy JSON"
  type        = string
  default     = null
}

variable "ecr_lifecycle_policy" {
  description = "ECR lifecycle policy JSON"
  type        = string
  default     = null
}

# ECS Task Definition Variables
variable "task_family" {
  description = "Task definition family name"
  type        = string
  default     = "line_ods_test_task_terraform"
}

variable "task_role_arn" {
  description = "ARN of IAM role that tasks can use to make API requests to authorized AWS services"
  type        = string
  default     = ""
}

variable "execution_role_arn" {
  description = "ARN of the task execution role that the Amazon ECS container agent and Docker daemon can assume"
  type        = string
  default     = ""
}

variable "network_mode" {
  description = "Network mode to use for the containers in the task"
  type        = string
  default     = "awsvpc"
  validation {
    condition     = contains(["bridge", "host", "awsvpc", "none"], var.network_mode)
    error_message = "Network mode must be one of: bridge, host, awsvpc, none."
  }
}

variable "requires_compatibilities" {
  description = "Set of launch types required by the task"
  type        = list(string)
  default     = ["EC2"]
}

variable "task_cpu" {
  description = "Number of CPU units used by the task"
  type        = string
  default     = ""
}

variable "task_memory" {
  description = "Amount (in MiB) of memory used by the task"
  type        = string
  default     = ""
}

variable "pid_mode" {
  description = "Process namespace to use for the containers in the task"
  type        = string
  default     = null
}

variable "ipc_mode" {
  description = "IPC resource namespace to use for the containers in the task"
  type        = string
  default     = null
}

variable "runtime_platform" {
  description = "Runtime platform configuration"
  type = object({
    cpu_architecture        = string
    operating_system_family = string
  })
  default = null
}

variable "ephemeral_storage_size" {
  description = "Size of the ephemeral storage in GiB"
  type        = number
  default     = null
}

variable "task_tags" {
  description = "Tags for the task definition"
  type        = map(string)
  default     = {}
}

# Container Definition Variables
variable "container_name" {
  description = "Name of the container"
  type        = string
  default     = "line-ods-terraform"
}

variable "container_image" {
  description = "Docker image to use for the container"
  type        = string
  default     = ""
}

variable "container_cpu" {
  description = "Number of CPU units reserved for the container"
  type        = number
  default     = 0
}

variable "container_memory" {
  description = "Hard limit of memory (in MiB) to present to the container"
  type        = number
  default     = 0
}

variable "container_essential" {
  description = "Whether the container is essential"
  type        = bool
  default     = true
}

variable "repository_credentials_parameter" {
  description = "ARN of the credentials parameter for private repository"
  type        = string
  default     = null
}

variable "port_mappings" {
  description = "List of port mappings for the container"
  type = list(object({
    containerPort      = number
    hostPort           = optional(number)
    protocol           = string
    name               = string
    appProtocol        = optional(string)
    containerPortRange = optional(string)
  }))
  default = []
}

variable "environment_variables" {
  description = "List of environment variables for the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "environment_files" {
  description = "List of environment files for the container"
  type = list(object({
    value = string
    type  = string
  }))
  default = []
}

variable "secrets" {
  description = "List of secrets for the container"
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

variable "mount_points" {
  description = "List of mount points for the container"
  type = list(object({
    sourceVolume  = string
    containerPath = string
    readOnly      = bool
  }))
  default = []
}

variable "volumes_from" {
  description = "List of volumes to mount from another container"
  type = list(object({
    sourceContainer = string
    readOnly        = bool
  }))
  default = []
}

variable "entry_point" {
  description = "Entry point for the container"
  type        = list(string)
  default     = []
}

variable "command" {
  description = "Command to run in the container"
  type        = list(string)
  default     = []
}

variable "health_check" {
  description = "Health check configuration for the container"
  type = object({
    command      = list(string)
    interval     = number
    timeout      = number
    retries      = number
    start_period = number
  })
  default = null
}

variable "log_configuration" {
  description = "Log configuration for the container"
  type = object({
    log_driver = string
    options    = map(string)
    secret_options = list(object({
      name      = string
      valueFrom = string
    }))
  })
  default = null
}

variable "linux_parameters" {
  description = "Linux-specific options for the container"
  type = object({
    capabilities = object({
      add  = list(string)
      drop = list(string)
    })
    devices = list(object({
      hostPath      = string
      containerPath = string
      permissions   = list(string)
    }))
    init_process_enabled = bool
    shared_memory_size   = number
    tmpfs = list(object({
      containerPath = string
      size          = number
      mountOptions  = list(string)
    }))
    max_swap   = number
    swappiness = number
  })
  default = null
}

variable "container_depends_on" {
  description = "Container dependencies"
  type = list(object({
    containerName = string
    condition     = string
  }))
  default = []
}

variable "start_timeout" {
  description = "Time to wait for container to start"
  type        = number
  default     = null
}

variable "stop_timeout" {
  description = "Time to wait for container to stop"
  type        = number
  default     = null
}

variable "hostname" {
  description = "Hostname to use for the container"
  type        = string
  default     = null
}

variable "user" {
  description = "User to run the container as"
  type        = string
  default     = null
}

variable "working_directory" {
  description = "Working directory for the container"
  type        = string
  default     = null
}

variable "disable_networking" {
  description = "Disable networking for the container"
  type        = bool
  default     = null
}

variable "privileged" {
  description = "Run container in privileged mode"
  type        = bool
  default     = null
}

variable "readonly_root_filesystem" {
  description = "Mount root filesystem as read-only"
  type        = bool
  default     = null
}

variable "dns_servers" {
  description = "List of DNS servers for the container"
  type        = list(string)
  default     = []
}

variable "dns_search_domains" {
  description = "List of DNS search domains for the container"
  type        = list(string)
  default     = []
}

variable "extra_hosts" {
  description = "List of extra hosts for the container"
  type = list(object({
    hostname  = string
    ipAddress = string
  }))
  default = []
}

variable "docker_security_options" {
  description = "List of Docker security options"
  type        = list(string)
  default     = []
}

variable "interactive" {
  description = "Keep STDIN open even if not attached"
  type        = bool
  default     = null
}

variable "pseudo_terminal" {
  description = "Allocate a pseudo-TTY"
  type        = bool
  default     = null
}

variable "docker_labels" {
  description = "Docker labels for the container"
  type        = map(string)
  default     = {}
}

variable "ulimits" {
  description = "List of ulimits for the container"
  type = list(object({
    name      = string
    softLimit = number
    hardLimit = number
  }))
  default = []
}

variable "system_controls" {
  description = "List of system controls for the container"
  type = list(object({
    namespace = string
    value     = string
  }))
  default = []
}

variable "resource_requirements" {
  description = "List of resource requirements for the container"
  type = list(object({
    value = string
    type  = string
  }))
  default = []
}

variable "firelens_configuration" {
  description = "FireLens configuration for the container"
  type = object({
    type    = string
    options = map(string)
  })
  default = null
}

variable "credential_specs" {
  description = "List of credential specs for the container"
  type        = list(string)
  default     = []
}

variable "volumes" {
  description = "List of volumes for the task"
  type = list(object({
    name = string
    host = object({
      source_path = string
    })
    docker_volume_configuration = object({
      scope         = string
      autoprovision = bool
      driver        = string
      driver_opts   = map(string)
      labels        = map(string)
    })
    efs_volume_configuration = object({
      file_system_id          = string
      root_directory          = string
      transit_encryption      = string
      transit_encryption_port = number
      authorization_config = object({
        access_point_id = string
        iam             = string
      })
    })
    fsx_windows_file_server_volume_configuration = object({
      file_system_id = string
      root_directory = string
      authorization_config = object({
        credentials_parameter = string
        domain                = string
      })
    })
  }))
  default = []
}

variable "placement_constraints" {
  description = "List of placement constraints for the task"
  type = list(object({
    type       = string
    expression = string
  }))
  default = []
}

variable "proxy_configuration" {
  description = "Proxy configuration for the task"
  type = object({
    type           = string
    container_name = string
    properties     = map(string)
  })
  default = null
}

variable "inference_accelerators" {
  description = "List of inference accelerators for the task"
  type = list(object({
    device_name = string
    device_type = string
  }))
  default = []
}

# Load Balancer Variables
variable "load_balancer_name" {
  description = "Name of the load balancer"
  type        = string
  default     = "Line-ODS-TEST-terraform"
}

variable "load_balancer_type" {
  description = "Type of load balancer"
  type        = string
  default     = "network"
  validation {
    condition     = contains(["application", "network", "gateway"], var.load_balancer_type)
    error_message = "Load balancer type must be one of: application, network, gateway."
  }
}

variable "load_balancer_scheme" {
  description = "Load balancer scheme"
  type        = string
  default     = "internal"
  validation {
    condition     = contains(["internet-facing", "internal"], var.load_balancer_scheme)
    error_message = "Load balancer scheme must be either internet-facing or internal."
  }
}

variable "ip_address_type" {
  description = "IP address type for the load balancer"
  type        = string
  default     = "ipv4"
  validation {
    condition     = contains(["ipv4", "dualstack"], var.ip_address_type)
    error_message = "IP address type must be either ipv4 or dualstack."
  }
}

variable "subnet_mappings" {
  description = "List of subnet mappings for the load balancer"
  type = list(object({
    subnet_id            = string
    allocation_id        = string
    private_ipv4_address = string
    ipv6_address         = string
  }))
  default = []
}

variable "customer_owned_ipv4_pool" {
  description = "Customer owned IPv4 pool for the load balancer"
  type        = string
  default     = null
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for the load balancer"
  type        = bool
  default     = false
}

variable "enable_cross_zone_load_balancing" {
  description = "Enable cross-zone load balancing"
  type        = bool
  default     = false
}

variable "access_logs" {
  description = "Access logs configuration"
  type = object({
    bucket  = string
    prefix  = string
    enabled = bool
  })
  default = null
}

# Target Group Variables
variable "target_group_name" {
  description = "Name of the target group"
  type        = string
  default     = "Line-ODS-TEST-TG-terraform"
}

variable "target_group_port" {
  description = "Port for the target group"
  type        = number
  default     = 80
}

variable "target_group_protocol" {
  description = "Protocol for the target group"
  type        = string
  default     = "TCP"
}

variable "target_group_protocol_version" {
  description = "Protocol version for the target group"
  type        = string
  default     = null
}

variable "target_type" {
  description = "Type of target for the target group"
  type        = string
  default     = "ip"
  validation {
    condition     = contains(["instance", "ip", "lambda", "alb"], var.target_type)
    error_message = "Target type must be one of: instance, ip, lambda, alb."
  }
}

variable "target_group_ip_address_type" {
  description = "IP address type for the target group"
  type        = string
  default     = "ipv4"
}

variable "preserve_client_ip" {
  description = "Preserve client IP addresses"
  type        = bool
  default     = null
}

variable "proxy_protocol_v2" {
  description = "Enable proxy protocol v2"
  type        = bool
  default     = null
}

# Health Check Variables
variable "health_check_enabled" {
  description = "Enable health checks"
  type        = bool
  default     = true
}

variable "healthy_threshold_count" {
  description = "Number of consecutive health checks before target is healthy"
  type        = number
  default     = 5
}

variable "unhealthy_threshold_count" {
  description = "Number of consecutive health check failures before target is unhealthy"
  type        = number
  default     = 2
}

variable "health_check_timeout_seconds" {
  description = "Health check timeout in seconds"
  type        = number
  default     = 10
}

variable "health_check_interval_seconds" {
  description = "Health check interval in seconds"
  type        = number
  default     = 30
}

variable "health_check_path" {
  description = "Health check path (for HTTP/HTTPS)"
  type        = string
  default     = null
}

variable "health_check_matcher" {
  description = "Health check matcher (HTTP codes or GRPC codes)"
  type        = string
  default     = null
}

variable "health_check_port" {
  description = "Health check port"
  type        = string
  default     = "traffic-port"
}

variable "health_check_protocol" {
  description = "Health check protocol"
  type        = string
  default     = "TCP"
}

variable "stickiness" {
  description = "Stickiness configuration for target group"
  type = object({
    type            = string
    cookie_duration = number
    cookie_name     = string
    enabled         = bool
  })
  default = null
}

# Listener Variables
variable "listener_port" {
  description = "Port for the listener"
  type        = number
  default     = 80
}

variable "listener_protocol" {
  description = "Protocol for the listener"
  type        = string
  default     = "TCP"
}

variable "ssl_policy" {
  description = "SSL policy for HTTPS/TLS listeners"
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ARN of the SSL certificate"
  type        = string
  default     = null
}

variable "alpn_policy" {
  description = "ALPN policy for the listener"
  type        = string
  default     = null
}

variable "additional_listeners" {
  description = "Additional listeners for the load balancer"
  type = map(object({
    port            = number
    protocol        = string
    ssl_policy      = string
    certificate_arn = string
    alpn_policy     = string
    default_actions = list(object({
      type = string
      target_groups = list(object({
        arn    = string
        weight = number
      }))
      port         = string
      protocol     = string
      status_code  = string
      content_type = string
      message_body = string
    }))
  }))
  default = {}
}

# Target Group Attachment Variables
variable "target_group_attachments" {
  description = "Map of target group attachments"
  type = map(object({
    target_id        = string
    port             = number
    availability_zone = optional(string)
  }))
  default = {}
}

# Listener Rules Variables
variable "listener_rules" {
  description = "Map of listener rules for advanced routing"
  type = map(object({
    priority    = number
    action_type = string
    weight      = optional(number, 100)
    conditions = list(object({
      field  = string
      values = list(string)
    }))
  }))
  default = {}
}

# ECS Service Variables (From Godzooky CloudFormation)
variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
  default     = "line_ods_terraform"  # Updated for Terraform naming
}

# ECS Cluster Configuration Variables
variable "cluster_configuration" {
  description = "ECS cluster configuration"
  type = object({
    kms_key_id = optional(string)
    logging    = optional(string, "DEFAULT")
    log_configuration = optional(object({
      cloud_watch_encryption_enabled = optional(bool, false)
      cloud_watch_log_group_name     = optional(string)
      s3_bucket_name                 = optional(string)
      s3_bucket_encryption_enabled   = optional(bool, false)
      s3_key_prefix                  = optional(string)
    }))
  })
  default = null
}

variable "cluster_settings" {
  description = "ECS cluster settings"
  type = list(object({
    name  = string
    value = string
  }))
  default = [
    {
      name  = "containerInsights"
      value = "enabled"
    }
  ]
}

variable "service_connect_defaults" {
  description = "Service connect defaults for the cluster"
  type = object({
    namespace = string
  })
  default = null
}

variable "ecs_service_name" {
  description = "Name of the ECS service"
  type        = string
  default     = "line_ods_test_svc_godzooky"
}

variable "health_check_grace_period" {
  description = "Health check grace period in seconds"
  type        = number
  default     = 300
}

variable "desired_count" {
  description = "Desired number of tasks"
  type        = number
  default     = 1
}

variable "assign_public_ip" {
  description = "Assign public IP to tasks"
  type        = bool
  default     = false
}

variable "platform_version" {
  description = "Platform version for Fargate"
  type        = string
  default     = "LATEST"
}

# Deployment Configuration Variables (From Godzooky CloudFormation)
variable "maximum_percent" {
  description = "Maximum percent of tasks during deployment"
  type        = number
  default     = 200
}

variable "minimum_healthy_percent" {
  description = "Minimum healthy percent of tasks during deployment"
  type        = number
  default     = 100
}

variable "deployment_circuit_breaker" {
  description = "Enable deployment circuit breaker"
  type        = bool
  default     = true
}

variable "circuit_breaker_rollback" {
  description = "Enable circuit breaker rollback"
  type        = bool
  default     = true
}

# ECS Service Variables
variable "service_desired_count" {
  description = "Desired number of tasks for the ECS service"
  type        = number
  default     = 1
}

variable "service_platform_version" {
  description = "Fargate platform version for the service"
  type        = string
  default     = "1.4.0"
}

variable "service_assign_public_ip" {
  description = "Assign public IP to Fargate tasks"
  type        = bool
  default     = false
}

variable "deployment_circuit_breaker_enable" {
  description = "Enable deployment circuit breaker for the service"
  type        = bool
  default     = true
}

variable "deployment_circuit_breaker_rollback" {
  description = "Enable circuit breaker rollback for the service"
  type        = bool
  default     = true
}

variable "deployment_maximum_percent" {
  description = "Maximum percentage of tasks that can be running during deployment"
  type        = number
  default     = 200
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum percentage of healthy tasks during deployment"
  type        = number
  default     = 0
}

variable "health_check_grace_period_seconds" {
  description = "Health check grace period in seconds"
  type        = number
  default     = 250
}

variable "scheduling_strategy" {
  description = "Scheduling strategy for the service"
  type        = string
  default     = "REPLICA"
}

variable "deployment_controller_type" {
  description = "Type of deployment controller"
  type        = string
  default     = "ECS"
}

variable "enable_ecs_managed_tags" {
  description = "Enable ECS managed tags"
  type        = bool
  default     = true
}

variable "propagate_tags" {
  description = "How to propagate tags"
  type        = string
  default     = "NONE"
}

variable "enable_execute_command" {
  description = "Enable ECS Exec for debugging"
  type        = bool
  default     = false
}

variable "service_tags" {
  description = "Additional tags for the ECS service"
  type        = map(string)
  default     = {}
}

# ===============================================================================
# CONFIGURABLE NAMING VARIABLES
# ===============================================================================

variable "cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
  default     = "line_ods_terraform"
}

variable "service_name" {
  description = "Name of the ECS service"
  type        = string
  default     = "line_ods_test_svc_terraform"
}

variable "cluster_tags" {
  description = "Additional tags for the ECS cluster"
  type        = map(string)
  default     = {}
}