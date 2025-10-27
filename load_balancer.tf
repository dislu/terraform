# =============================================================================
# NETWORK LOAD BALANCER (NLB) CONFIGURATION
# Layer 4 load balancer for TCP/UDP traffic
# Supports using existing load balancer if it already exists
# =============================================================================

# Check if load balancer exists using AWS CLI
data "external" "lb_exists" {
  program = ["powershell", "-Command", <<-EOF
    try {
      $result = aws elbv2 describe-load-balancers --names "${var.load_balancer_name}" --query "LoadBalancers[0].LoadBalancerArn" --output text
      if ($result -and $result -ne "None" -and $result -notlike "*error*" -and $result -notlike "*could not be found*" -and $result -notlike "*ValidationException*") {
        $result = $result.Trim()
        Write-Output "{`"exists`": `"true`", `"arn`": `"$result`"}"
      } else {
        Write-Output "{`"exists`": `"false`", `"arn`": `"`"}"
      }
    } catch {
      Write-Output "{`"exists`": `"false`", `"arn`": `"`"}"
    }
EOF
  ]
}

# Local value to determine if we should create the load balancer
locals {
  create_load_balancer = data.external.lb_exists.result.exists == "false"
  existing_lb_arn      = data.external.lb_exists.result.arn
}

# Network Load Balancer (conditional creation)
resource "aws_lb" "main" {
  count = local.create_load_balancer ? 1 : 0
  
  name               = var.load_balancer_name
  load_balancer_type = var.load_balancer_type
  internal           = var.load_balancer_scheme == "internal"
  ip_address_type    = var.ip_address_type

  # Subnets
  subnets = var.subnets

  # Security Groups (Not applicable for NLB)
  # NLB operates at Layer 4 and doesn't use security groups
  # Security is managed at the instance/target level

  # Subnet Mappings
  dynamic "subnet_mapping" {
    for_each = var.subnet_mappings
    content {
      subnet_id            = subnet_mapping.value.subnet_id
      allocation_id        = subnet_mapping.value.allocation_id
      private_ipv4_address = subnet_mapping.value.private_ipv4_address
      ipv6_address         = subnet_mapping.value.ipv6_address
    }
  }

  # Customer Owned IPv4 Pool
  customer_owned_ipv4_pool = var.customer_owned_ipv4_pool

  # Enable deletion protection
  enable_deletion_protection = var.enable_deletion_protection

  # Enable cross zone load balancing
  enable_cross_zone_load_balancing = var.enable_cross_zone_load_balancing

  # Access logs
  dynamic "access_logs" {
    for_each = var.access_logs != null ? [var.access_logs] : []
    content {
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
      enabled = access_logs.value.enabled
    }
  }

  tags = merge(var.common_tags, {
    Name = var.load_balancer_name
  })
}

# Data source to get existing load balancer details when not creating new one
data "aws_lb" "existing_details" {
  count = local.create_load_balancer ? 0 : 1
  arn   = local.existing_lb_arn
}

# Local values for load balancer attributes (works for both existing and new)
locals {
  load_balancer_arn        = local.create_load_balancer ? aws_lb.main[0].arn : local.existing_lb_arn
  load_balancer_arn_suffix = local.create_load_balancer ? aws_lb.main[0].arn_suffix : data.aws_lb.existing_details[0].arn_suffix
  load_balancer_dns_name   = local.create_load_balancer ? aws_lb.main[0].dns_name : data.aws_lb.existing_details[0].dns_name
  load_balancer_zone_id    = local.create_load_balancer ? aws_lb.main[0].zone_id : data.aws_lb.existing_details[0].zone_id
  load_balancer_vpc_id     = local.create_load_balancer ? aws_lb.main[0].vpc_id : data.aws_lb.existing_details[0].vpc_id
}

# Target Group
resource "aws_lb_target_group" "main" {
  name               = var.target_group_name
  port               = var.target_group_port
  protocol           = var.target_group_protocol
  protocol_version   = var.target_group_protocol_version
  vpc_id             = var.vpc_id
  target_type        = var.target_type
  ip_address_type    = var.target_group_ip_address_type
  preserve_client_ip = var.preserve_client_ip
  proxy_protocol_v2  = var.proxy_protocol_v2

  # Health Check Configuration (NLB specific)
  health_check {
    enabled             = var.health_check_enabled
    healthy_threshold   = var.healthy_threshold_count
    unhealthy_threshold = var.unhealthy_threshold_count
    timeout             = var.health_check_timeout_seconds
    interval            = var.health_check_interval_seconds
    # For NLB, path and matcher are only used with HTTP/HTTPS protocols
    path                = var.target_group_protocol == "TCP" ? null : var.health_check_path
    matcher             = var.target_group_protocol == "TCP" ? null : var.health_check_matcher
    port                = var.health_check_port
    protocol            = var.health_check_protocol
  }

  # Stickness Configuration (NLB specific)
  # NLB supports source IP affinity for TCP traffic
  dynamic "stickiness" {
    for_each = var.stickiness != null && var.target_group_protocol != "TCP" ? [var.stickiness] : []
    content {
      type            = stickiness.value.type
      cookie_duration = stickiness.value.cookie_duration
      cookie_name     = stickiness.value.cookie_name
      enabled         = stickiness.value.enabled
    }
  }

  tags = merge(var.common_tags, {
    Name = var.target_group_name
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Load Balancer Listener (NLB specific)
resource "aws_lb_listener" "main" {
  load_balancer_arn = local.load_balancer_arn
  port              = var.listener_port
  protocol          = var.listener_protocol
  
  # SSL/TLS settings (only for TLS protocol)
  ssl_policy      = var.listener_protocol == "TLS" ? var.ssl_policy : null
  certificate_arn = var.listener_protocol == "TLS" ? var.certificate_arn : null
  alpn_policy     = var.listener_protocol == "TLS" ? var.alpn_policy : null

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  tags = merge(var.common_tags, {
    Name = "${var.load_balancer_name}-listener-${var.listener_port}"
  })

  depends_on = [aws_lb_target_group.main]
}

# Additional Listeners
resource "aws_lb_listener" "additional" {
  for_each = var.additional_listeners

  load_balancer_arn = local.load_balancer_arn
  port              = each.value.port
  protocol          = each.value.protocol
  ssl_policy        = each.value.ssl_policy
  certificate_arn   = each.value.certificate_arn
  alpn_policy       = each.value.alpn_policy

  dynamic "default_action" {
    for_each = each.value.default_actions
    content {
      type = default_action.value.type

      dynamic "forward" {
        for_each = default_action.value.type == "forward" ? [default_action.value] : []
        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups
            content {
              arn    = target_group.value.arn
              weight = target_group.value.weight
            }
          }
        }
      }

      dynamic "redirect" {
        for_each = default_action.value.type == "redirect" ? [default_action.value] : []
        content {
          port        = redirect.value.port
          protocol    = redirect.value.protocol
          status_code = redirect.value.status_code
        }
      }

      dynamic "fixed_response" {
        for_each = default_action.value.type == "fixed-response" ? [default_action.value] : []
        content {
          content_type = fixed_response.value.content_type
          message_body = fixed_response.value.message_body
          status_code  = fixed_response.value.status_code
        }
      }
    }
  }

  tags = var.common_tags
}

# Target Group Attachments (for manual target registration)
resource "aws_lb_target_group_attachment" "main" {
  for_each = var.target_group_attachments

  target_group_arn = aws_lb_target_group.main.arn
  target_id        = each.value.target_id
  port             = each.value.port
  availability_zone = each.value.availability_zone
}

# Listener Rules (for advanced routing)
resource "aws_lb_listener_rule" "main" {
  for_each = var.listener_rules

  listener_arn = aws_lb_listener.main.arn
  priority     = each.value.priority

  action {
    type             = each.value.action_type
    target_group_arn = each.value.action_type == "forward" ? aws_lb_target_group.main.arn : null

    dynamic "forward" {
      for_each = each.value.action_type == "forward" ? [each.value] : []
      content {
        target_group {
          arn    = aws_lb_target_group.main.arn
          weight = each.value.weight
        }
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.conditions
    content {
      dynamic "path_pattern" {
        for_each = condition.value.field == "path-pattern" ? [condition.value] : []
        content {
          values = condition.value.values
        }
      }

      dynamic "host_header" {
        for_each = condition.value.field == "host-header" ? [condition.value] : []
        content {
          values = condition.value.values
        }
      }
    }
  }

  tags = var.common_tags
}