# Configurable Infrastructure Naming Guide

## Overview ✨
All infrastructure resource names are now fully configurable through the `Deploy-ECS-Automation.ps1` script. Simply modify the `$INFRASTRUCTURE_CONFIG` hashtable to customize all resource names according to your naming conventions.

## Configuration Location 📍
**File**: `Deploy-ECS-Automation.ps1`  
**Section**: Lines ~30-50 (INFRASTRUCTURE_CONFIG hashtable)

## Configurable Resources 🏗️

### ECR Repository
```powershell
ECR_REPOSITORY_NAME = "line_ods_test_terraform_ecr_godzooky_pg"
```
**Controls**: ECR repository name for container images

### ECS Resources
```powershell
ECS_CLUSTER_NAME = "line_ods_terraform"
ECS_SERVICE_NAME = "line_ods_test_svc_terraform" 
ECS_TASK_FAMILY = "line_ods_test_terraform_task_godzooky_pg"
ECS_CONTAINER_NAME = "line_ods_test_terraform_cnr_godzooky_pg"
```
**Controls**: 
- ECS cluster name
- ECS service name
- Task definition family name
- Container name within tasks

### Load Balancer Resources  
```powershell
LOAD_BALANCER_NAME = "line-ods-test-terraform-nlb"
TARGET_GROUP_NAME = "Line-ODS-TEST-TG-terraform"
```
**Controls**:
- Network Load Balancer name
- Target Group name for health checks

### Resource Tags
```powershell
PROJECT_TAG = "Line_ODS_Terraform"
ENVIRONMENT_TAG = "Test" 
MANAGED_BY_TAG = "Terraform"
```
**Controls**: Standard tags applied to all resources

## How It Works 🔧

### 1. Configuration Processing
The script reads the `$INFRASTRUCTURE_CONFIG` hashtable and generates a `terraform.auto.tfvars` file with all the custom names.

### 2. Terraform Variables
The following Terraform variables are automatically populated:
- `cluster_name` - ECS cluster name
- `service_name` - ECS service name  
- `task_family` - Task definition family
- `container_name` - Container name
- `ecr_repository_name` - ECR repository name
- `load_balancer_name` - Load balancer name
- `target_group_name` - Target group name
- `common_tags` - Standard resource tags

### 3. Resource Creation
All Terraform resources use these variables instead of hardcoded names, ensuring consistency across the entire infrastructure.

## Example Customization 📝

To deploy with custom names for a production environment:

```powershell
# Edit Deploy-ECS-Automation.ps1
$INFRASTRUCTURE_CONFIG = @{
    # Production ECR Repository
    ECR_REPOSITORY_NAME = "mycompany_prod_api_ecr"
    
    # Production ECS Resources  
    ECS_CLUSTER_NAME = "mycompany_prod_cluster"
    ECS_SERVICE_NAME = "mycompany_prod_api_service"
    ECS_TASK_FAMILY = "mycompany_prod_api_task"
    ECS_CONTAINER_NAME = "mycompany_prod_api_container"
    
    # Production Load Balancer
    LOAD_BALANCER_NAME = "mycompany-prod-api-nlb"
    TARGET_GROUP_NAME = "MyCompany-PROD-API-TG"
    
    # Production Tags
    PROJECT_TAG = "MyCompany_API"
    ENVIRONMENT_TAG = "Production"
    MANAGED_BY_TAG = "Terraform"
}
```

## Automatic File Generation 🤖

When you run the deployment script, it automatically creates:

**`terraform.auto.tfvars`** - Contains all the configured names
```hcl
# Auto-generated from Deploy-ECS-Automation.ps1
cluster_name = "mycompany_prod_cluster"
service_name = "mycompany_prod_api_service"  
ecr_repository_name = "mycompany_prod_api_ecr"
# ... all other configured values
```

## Deployment Commands 🚀

After customizing the configuration:

```powershell
# Deploy with custom configuration
.\Deploy-ECS-Automation.ps1 -SkipConfirmation

# Test configuration without deploying
.\Deploy-ECS-Automation.ps1 -DryRun

# Deploy with confirmation prompts  
.\Deploy-ECS-Automation.ps1
```

## Resource Mapping 🗺️

| Configuration Key | Terraform Variable | AWS Resource |
|-------------------|-------------------|--------------|
| ECR_REPOSITORY_NAME | ecr_repository_name | ECR Repository |
| ECS_CLUSTER_NAME | cluster_name | ECS Cluster |
| ECS_SERVICE_NAME | service_name | ECS Service |
| ECS_TASK_FAMILY | task_family | Task Definition |
| ECS_CONTAINER_NAME | container_name | Container Definition |
| LOAD_BALANCER_NAME | load_balancer_name | Network Load Balancer |
| TARGET_GROUP_NAME | target_group_name | Target Group |

## Benefits ✅

1. **Consistency** - All resource names follow your naming convention
2. **Environment Separation** - Easy to deploy to multiple environments
3. **Team Standards** - Enforce company naming standards
4. **Automation Ready** - Perfect for CI/CD pipelines
5. **No Manual Edits** - All changes in one configuration location

## Validation ✅

The Terraform configuration validates successfully with configurable naming:
```
Success! The configuration is valid.
```

All resource references are properly updated to use variables instead of hardcoded names.

---

**Ready for Deployment!** 🎯  
Customize the `$INFRASTRUCTURE_CONFIG` in `Deploy-ECS-Automation.ps1` and run your deployment!