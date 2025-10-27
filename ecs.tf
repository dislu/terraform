# =============================================================================
# ECS CLUSTER CONFIGURATION
# =============================================================================

# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = var.cluster_name

  # Cluster Configuration
  dynamic "configuration" {
    for_each = var.cluster_configuration != null ? [var.cluster_configuration] : []
    content {
      execute_command_configuration {
        kms_key_id = configuration.value.kms_key_id
        logging    = configuration.value.logging

        dynamic "log_configuration" {
          for_each = configuration.value.log_configuration != null ? [configuration.value.log_configuration] : []
          content {
            cloud_watch_encryption_enabled = log_configuration.value.cloud_watch_encryption_enabled
            cloud_watch_log_group_name     = log_configuration.value.cloud_watch_log_group_name
            s3_bucket_name                 = log_configuration.value.s3_bucket_name
            s3_bucket_encryption_enabled   = log_configuration.value.s3_bucket_encryption_enabled
            s3_key_prefix                  = log_configuration.value.s3_key_prefix
          }
        }
      }
    }
  }

  # Cluster Settings
  dynamic "setting" {
    for_each = var.cluster_settings
    content {
      name  = setting.value.name
      value = setting.value.value
    }
  }

  # Service Connect Defaults
  dynamic "service_connect_defaults" {
    for_each = var.service_connect_defaults != null ? [var.service_connect_defaults] : []
    content {
      namespace = service_connect_defaults.value.namespace
    }
  }

  tags = merge(var.common_tags, var.cluster_tags, {
    Name = var.cluster_name
  })
}

# =============================================================================
# ECS TASK DEFINITION CONFIGURATION
# =============================================================================

# ECS Task Definition
resource "aws_ecs_task_definition" "main" {
  family                   = var.task_family
  task_role_arn            = var.task_role_arn
  execution_role_arn       = var.execution_role_arn
  network_mode             = var.network_mode
  requires_compatibilities = var.requires_compatibilities
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  pid_mode                 = var.pid_mode
  ipc_mode                 = var.ipc_mode

  # Runtime Platform
  dynamic "runtime_platform" {
    for_each = var.runtime_platform != null ? [var.runtime_platform] : []
    content {
      cpu_architecture        = runtime_platform.value.cpu_architecture
      operating_system_family = runtime_platform.value.operating_system_family
    }
  }

  # Ephemeral Storage
  dynamic "ephemeral_storage" {
    for_each = var.ephemeral_storage_size != null ? [1] : []
    content {
      size_in_gib = var.ephemeral_storage_size
    }
  }

  # Container Definitions
  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = local.ecr_repository_uri
      cpu       = var.container_cpu
      memory    = var.container_memory
      essential = var.container_essential

      # Repository Credentials
      repositoryCredentials = var.repository_credentials_parameter != null ? {
        credentialsParameter = var.repository_credentials_parameter
      } : null

      # Port Mappings
      portMappings = var.port_mappings

      # Environment Variables
      environment = var.environment_variables

      # Environment Files
      environmentFiles = var.environment_files

      # Secrets
      secrets = var.secrets

      # Mount Points
      mountPoints = var.mount_points

      # Volumes From
      volumesFrom = var.volumes_from

      # Entry Point and Command
      entryPoint = var.entry_point
      command    = var.command

      # Health Check
      healthCheck = var.health_check != null ? {
        command     = var.health_check.command
        interval    = var.health_check.interval
        timeout     = var.health_check.timeout
        retries     = var.health_check.retries
        startPeriod = var.health_check.start_period
      } : null

      # Log Configuration
      logConfiguration = var.log_configuration != null ? {
        logDriver     = var.log_configuration.log_driver
        options       = var.log_configuration.options
        secretOptions = var.log_configuration.secret_options
      } : null

      # Linux Parameters
      linuxParameters = var.linux_parameters != null ? {
        capabilities       = var.linux_parameters.capabilities
        devices            = var.linux_parameters.devices
        initProcessEnabled = var.linux_parameters.init_process_enabled
        sharedMemorySize   = var.linux_parameters.shared_memory_size
        tmpfs              = var.linux_parameters.tmpfs
        maxSwap            = var.linux_parameters.max_swap
        swappiness         = var.linux_parameters.swappiness
      } : null

      # Depends On
      dependsOn = var.container_depends_on

      # Other Settings
      startTimeout           = var.start_timeout
      stopTimeout            = var.stop_timeout
      hostname               = var.hostname
      user                   = var.user
      workingDirectory       = var.working_directory
      disableNetworking      = var.disable_networking
      privileged             = var.privileged
      readonlyRootFilesystem = var.readonly_root_filesystem
      dnsServers             = var.dns_servers
      dnsSearchDomains       = var.dns_search_domains
      extraHosts             = var.extra_hosts
      dockerSecurityOptions  = var.docker_security_options
      interactive            = var.interactive
      pseudoTerminal         = var.pseudo_terminal
      dockerLabels           = var.docker_labels
      ulimits                = var.ulimits
      systemControls         = var.system_controls
      resourceRequirements   = var.resource_requirements
      firelensConfiguration  = var.firelens_configuration
      credentialSpecs        = var.credential_specs
    }
  ])

  # Volumes
  dynamic "volume" {
    for_each = var.volumes
    content {
      name = volume.value.name

      # Host Volume
      host_path = volume.value.host != null ? volume.value.host.source_path : null

      # Docker Volume Configuration
      dynamic "docker_volume_configuration" {
        for_each = volume.value.docker_volume_configuration != null ? [volume.value.docker_volume_configuration] : []
        content {
          scope         = docker_volume_configuration.value.scope
          autoprovision = docker_volume_configuration.value.autoprovision
          driver        = docker_volume_configuration.value.driver
          driver_opts   = docker_volume_configuration.value.driver_opts
          labels        = docker_volume_configuration.value.labels
        }
      }

      # EFS Volume Configuration
      dynamic "efs_volume_configuration" {
        for_each = volume.value.efs_volume_configuration != null ? [volume.value.efs_volume_configuration] : []
        content {
          file_system_id          = efs_volume_configuration.value.file_system_id
          root_directory          = efs_volume_configuration.value.root_directory
          transit_encryption      = efs_volume_configuration.value.transit_encryption
          transit_encryption_port = efs_volume_configuration.value.transit_encryption_port

          dynamic "authorization_config" {
            for_each = efs_volume_configuration.value.authorization_config != null ? [efs_volume_configuration.value.authorization_config] : []
            content {
              access_point_id = authorization_config.value.access_point_id
              iam             = authorization_config.value.iam
            }
          }
        }
      }

      # FSx Windows File Server Volume Configuration
      dynamic "fsx_windows_file_server_volume_configuration" {
        for_each = volume.value.fsx_windows_file_server_volume_configuration != null ? [volume.value.fsx_windows_file_server_volume_configuration] : []
        content {
          file_system_id = fsx_windows_file_server_volume_configuration.value.file_system_id
          root_directory = fsx_windows_file_server_volume_configuration.value.root_directory

          authorization_config {
            credentials_parameter = fsx_windows_file_server_volume_configuration.value.authorization_config.credentials_parameter
            domain                = fsx_windows_file_server_volume_configuration.value.authorization_config.domain
          }
        }
      }
    }
  }

  # Placement Constraints
  dynamic "placement_constraints" {
    for_each = var.placement_constraints
    content {
      type       = placement_constraints.value.type
      expression = placement_constraints.value.expression
    }
  }

  # Proxy Configuration
  dynamic "proxy_configuration" {
    for_each = var.proxy_configuration != null ? [var.proxy_configuration] : []
    content {
      type           = proxy_configuration.value.type
      container_name = proxy_configuration.value.container_name
      properties     = proxy_configuration.value.properties
    }
  }

  # Inference Accelerators
  dynamic "inference_accelerator" {
    for_each = var.inference_accelerators
    content {
      device_name = inference_accelerator.value.device_name
      device_type = inference_accelerator.value.device_type
    }
  }

  tags = merge(var.common_tags, var.task_tags)
}

# ECS Service for Godzooky PostgreSQL application
resource "aws_ecs_service" "line_ods_test_terraform_svc_godzooky_pg" {
  name            = var.service_name
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.service_desired_count
  launch_type     = "FARGATE"
  platform_version = var.service_platform_version

  # Network configuration for Fargate
  network_configuration {
    subnets         = var.subnets
    security_groups = var.security_groups
    assign_public_ip = var.service_assign_public_ip
  }

  # Load balancer configuration
  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = var.container_name
    container_port   = var.target_group_port
  }

  # Deployment configuration
  deployment_maximum_percent         = var.deployment_maximum_percent
  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent

  # Deployment circuit breaker
  deployment_circuit_breaker {
    enable   = var.deployment_circuit_breaker_enable
    rollback = var.deployment_circuit_breaker_rollback
  }

  # Health check grace period
  health_check_grace_period_seconds = var.health_check_grace_period_seconds

  # Scheduling strategy
  scheduling_strategy = var.scheduling_strategy

  # Deployment controller
  deployment_controller {
    type = var.deployment_controller_type
  }

  # ECS managed tags
  enable_ecs_managed_tags = var.enable_ecs_managed_tags
  propagate_tags         = var.propagate_tags
  enable_execute_command = var.enable_execute_command

  # Service tags
  tags = merge(var.common_tags, var.service_tags, {
    Name        = var.service_name
    Application = "Godzooky"
    Database    = "PostgreSQL"
    Port        = "25005"
  })

  # Ensure the load balancer is created before the service
  depends_on = [
    aws_lb_listener.main,
    aws_lb_target_group.main
  ]
}