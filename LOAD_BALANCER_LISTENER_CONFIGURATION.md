# Load Balancer Listener & Target Group Configuration

## 🎯 Overview

Enhanced the Terraform configuration to properly configure Network Load Balancer (NLB) listeners with target group attachments and advanced routing capabilities.

---

## ✅ **What Was Modified**

### 1. **Enhanced Listener Configuration** (`load_balancer.tf`)

#### **Before:**
- Basic listener with limited NLB optimization
- Generic SSL configuration for all protocols

#### **After:**
```hcl
# Load Balancer Listener (NLB specific)
resource "aws_lb_listener" "main" {
  load_balancer_arn = aws_lb.main.arn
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
```

### 2. **Added Target Group Attachments**

```hcl
# Target Group Attachments (for manual target registration)
resource "aws_lb_target_group_attachment" "main" {
  for_each = var.target_group_attachments

  target_group_arn = aws_lb_target_group.main.arn
  target_id        = each.value.target_id
  port             = each.value.port
  availability_zone = each.value.availability_zone
}
```

### 3. **Added Listener Rules for Advanced Routing**

```hcl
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
```

---

## 🔧 **New Variables Added** (`variables.tf`)

### **Target Group Attachments**
```hcl
variable "target_group_attachments" {
  description = "Map of target group attachments"
  type = map(object({
    target_id        = string
    port             = number
    availability_zone = optional(string)
  }))
  default = {}
}
```

### **Listener Rules**
```hcl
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
```

---

## 📋 **Configuration Examples** (`terraform.tfvars`)

### **Target Group Attachments Example**
```hcl
# Manual target registration examples
target_group_attachments = {
  "instance1" = {
    target_id = "i-1234567890abcdef0"  # EC2 Instance ID
    port      = 8080
  }
  "ip1" = {
    target_id        = "10.0.1.100"    # IP Address
    port             = 8080
    availability_zone = "ap-southeast-1a"
  }
}
```

### **Listener Rules Example**
```hcl
# Advanced routing rules
listener_rules = {
  "api_rule" = {
    priority    = 100
    action_type = "forward"
    weight      = 100
    conditions = [
      {
        field  = "path-pattern"
        values = ["/api/*"]
      }
    ]
  }
}
```

---

## 🎯 **Current Listener Configuration**

### **Active Configuration** (from `terraform.tfvars`):
```hcl
# Listener Configuration
listener_port     = 80        # NLB listens on port 80
listener_protocol = "TCP"     # Layer 4 TCP protocol

# Target Group Configuration  
target_group_name     = "Line-ODS-TEST-TG-terraform"
target_group_port     = 8080  # Targets listen on port 8080
target_group_protocol = "TCP" # TCP health checks

# Load Balancer
load_balancer_name = "Line-ODS-TEST-terraform"
load_balancer_type = "network" # Network Load Balancer
```

### **Traffic Flow:**
```
Internet/VPC → NLB (Port 80) → Listener → Target Group (Port 8080) → ECS Tasks
```

---

## 📊 **Enhanced Outputs** (`outputs.tf`)

### **New Listener Outputs:**
```hcl
output "listener_port" {
  description = "Port of the load balancer listener"
  value       = aws_lb_listener.main.port
}

output "listener_protocol" {
  description = "Protocol of the load balancer listener"  
  value       = aws_lb_listener.main.protocol
}
```

### **New Target Group Attachment Outputs:**
```hcl
output "target_group_attachments" {
  description = "Map of target group attachments"
  value       = aws_lb_target_group_attachment.main
}

output "listener_rules" {
  description = "Map of listener rules"
  value       = aws_lb_listener_rule.main
}
```

---

## 🚀 **Key Features Added**

### ✅ **1. NLB-Optimized Listener**
- **Conditional SSL**: Only applies SSL settings for TLS protocol
- **Proper Dependencies**: Ensures target group exists before listener
- **Enhanced Tagging**: Includes listener-specific tags

### ✅ **2. Target Group Attachments**
- **EC2 Instance Support**: Attach specific EC2 instances
- **IP Address Support**: Attach targets by IP address  
- **AZ Specification**: Optional availability zone targeting
- **Dynamic Registration**: Use `for_each` for multiple targets

### ✅ **3. Advanced Listener Rules**
- **Path-Based Routing**: Route based on URL patterns
- **Host-Based Routing**: Route based on host headers
- **Priority Management**: Control rule precedence
- **Weighted Routing**: Distribute traffic by weights

### ✅ **4. Improved Monitoring**
- **Enhanced Outputs**: More detailed listener information
- **Resource Tracking**: Monitor target attachments and rules
- **Configuration Visibility**: View active routing configuration

---

## 🎯 **Deployment Workflow**

### **Current Setup:**
1. **Network Load Balancer** → Created with internal scheme
2. **Target Group** → TCP health checks on port 8080  
3. **Listener** → Forwards port 80 traffic to target group
4. **Target Attachments** → Currently empty (configured for ECS auto-registration)
5. **Listener Rules** → Currently empty (default action forwards to target group)

### **For ECS Integration:**
- ECS Service will automatically register tasks with the target group
- No manual target group attachments needed for ECS
- Health checks will monitor ECS task health on port 8080

### **For Manual Target Registration:**
- Use `target_group_attachments` to manually register EC2 instances or IP addresses
- Useful for hybrid deployments or specific instance targeting

---

## ✅ **Validation Status**

```powershell
PS> terraform validate
Success! The configuration is valid.
```

### **Ready to Deploy:**
- ✅ Listener properly configured for NLB
- ✅ Target group correctly attached to listener
- ✅ Enhanced routing capabilities available
- ✅ All configurations validated
- ✅ Backward compatibility maintained

---

## 📝 **Next Steps**

1. **Deploy Infrastructure**: Run `terraform plan` and `terraform apply`
2. **ECS Integration**: Create ECS Service to auto-register with target group
3. **Health Check Monitoring**: Monitor target health in AWS console
4. **Advanced Routing**: Add listener rules as needed for complex routing
5. **Target Management**: Add manual targets if required for hybrid deployments

---

**Configuration Summary:**
- **Listener**: Port 80 TCP → Target Group Port 8080 TCP
- **Target Group**: Ready for ECS task registration  
- **Routing**: Default forward action + optional advanced rules
- **Attachments**: Configurable manual target registration
- **Health Checks**: TCP-based Layer 4 monitoring

The load balancer is now fully configured with enhanced listener capabilities and flexible target group management! 🎉