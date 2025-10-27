# AWS CLI Commands to Fetch Infrastructure Information

## 🏗️ **Fetch ECR Repositories with "ecr" in name**

```bash
# List all ECR repositories
aws ecr describe-repositories --region ap-southeast-1

# List repositories with "ecr" in the name
aws ecr describe-repositories --region ap-southeast-1 --query "repositories[?contains(repositoryName, 'ecr')]"

# Get detailed info for specific ECR repos
aws ecr describe-repositories --region ap-southeast-1 --repository-names line_ods_test_ecr_falcon --output table
```

## 🔄 **Fetch Load Balancers**

```bash
# List all load balancers
aws elbv2 describe-load-balancers --region ap-southeast-1

# List load balancers with "ecr" in name/tags
aws elbv2 describe-load-balancers --region ap-southeast-1 --query "LoadBalancers[?contains(LoadBalancerName, 'ecr') || contains(LoadBalancerName, 'ECR')]"

# Get specific load balancer
aws elbv2 describe-load-balancers --region ap-southeast-1 --names "Line-ODS-TEST-awsgodzooky" --output table
```

## 🎯 **Fetch Target Groups**

```bash
# List all target groups
aws elbv2 describe-target-groups --region ap-southeast-1

# List target groups with "ecr" in name
aws elbv2 describe-target-groups --region ap-southeast-1 --query "TargetGroups[?contains(TargetGroupName, 'ecr') || contains(TargetGroupName, 'ECR')]"
```

## 📋 **Fetch ECS Task Definitions (All)**

```bash
# List all task definition families
aws ecs list-task-definition-families --region ap-southeast-1

# List active task definitions
aws ecs list-task-definitions --region ap-southeast-1 --status ACTIVE

# Get specific task definition details
aws ecs describe-task-definition --region ap-southeast-1 --task-definition line_ods_test_task_terraform --output table
```

## 🔍 **Search Resources by Tags**

```bash
# Find resources tagged with ECR-related tags
aws resourcegroupstaggingapi get-resources --region ap-southeast-1 --tag-filters Key=Name,Values="*ecr*"

# Find resources by tag values
aws resourcegroupstaggingapi get-resources --region ap-southeast-1 --resource-type-filters "ecs:task-definition" "elasticloadbalancing:loadbalancer" "elasticloadbalancing:targetgroup" "ecr:repository"
```

## 📊 **Get Resource Summary**

```bash
# Get all resources in your account (filtered)
aws configservice list-discovered-resources --region ap-southeast-1 --resource-type AWS::ECR::Repository
aws configservice list-discovered-resources --region ap-southeast-1 --resource-type AWS::ElasticLoadBalancingV2::LoadBalancer
aws configservice list-discovered-resources --region ap-southeast-1 --resource-type AWS::ElasticLoadBalancingV2::TargetGroup
aws configservice list-discovered-resources --region ap-southeast-1 --resource-type AWS::ECS::TaskDefinition
```

## 🚀 **PowerShell Commands (If you prefer)**

```powershell
# ECR Repositories
aws ecr describe-repositories --region ap-southeast-1 --output json | ConvertFrom-Json | Select-Object -ExpandProperty repositories | Where-Object {$_.repositoryName -like "*ecr*"}

# Load Balancers  
aws elbv2 describe-load-balancers --region ap-southeast-1 --output json | ConvertFrom-Json | Select-Object -ExpandProperty LoadBalancers | Where-Object {$_.LoadBalancerName -like "*ecr*"}

# Target Groups
aws elbv2 describe-target-groups --region ap-southeast-1 --output json | ConvertFrom-Json | Select-Object -ExpandProperty TargetGroups | Where-Object {$_.TargetGroupName -like "*ecr*"}
```