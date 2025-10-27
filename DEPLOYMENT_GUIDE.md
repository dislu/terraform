# Container Image Migration and ECS Deployment Guide

This guide covers the complete process of migrating your container image from the existing ECR repository to the new Terraform-managed ECR repository and deploying the ECS service.

## Prerequisites ✅

- [x] Terraform configuration validated successfully
- [x] ECS service configuration added with Terraform naming conventions
- [ ] Authly session
- [ ] Docker installed and configured

## Step 1: Deploy Terraform Infrastructure 🏗️

First, you need to configure your AWS credentials and deploy the infrastructure:

### Configure AWS Credentials
```powershell
# Method 1: Configure AWS CLI (recommended)
aws configure
# Enter your Access Key ID, Secret Access Key, region (ap-southeast-1), and output format (json)

# Method 2: Set environment variables
$env:AWS_ACCESS_KEY_ID = "YOUR_ACCESS_KEY"
$env:AWS_SECRET_ACCESS_KEY = "YOUR_SECRET_KEY"
$env:AWS_DEFAULT_REGION = "ap-southeast-1"
```

### Deploy Infrastructure
```powershell
cd C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe plan
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe apply
```

**What gets created:**
- ECR Repository: `line_ods_test_terraform_ecr_godzooky_pg`
- ECS Cluster: `line_ods_terraform`
- ECS Task Definition: `line_ods_test_terraform_task_godzooky_pg`
- Network Load Balancer: `line-ods-test-terraform-nlb`
- Target Group: `Line-ODS-TEST-TG-terraform`
- Security groups and networking resources

## Step 2: Container Image Migration 🐳

After the infrastructure is deployed, migrate the container image:

### 2.1 Authenticate Docker to Both ECR Repositories

```powershell
# Get your account ID (save this for later steps)
$ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)
echo "Account ID: $ACCOUNT_ID"

# Authenticate to source ECR (existing repository)
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com

# Authenticate to target ECR (new Terraform repository)
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com
```

### 2.2 Pull Source Image

```powershell
# Pull the existing image from source repository
docker pull 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_ecr_godzooky_pg:latest
```

### 2.3 Tag and Push to New Repository

```powershell
# Tag the image for the new repository
docker tag 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_ecr_godzooky_pg:latest $ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform_ecr_godzooky_pg:latest

# Push to the new Terraform ECR repository
docker push $ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform_ecr_godzooky_pg:latest
```

### 2.4 Verify Image Migration

```powershell
# List images in new repository to confirm upload
aws ecr describe-images --repository-name line_ods_test_terraform_ecr_godzooky_pg --region ap-southeast-1
```

## Step 3: Deploy ECS Service 🚀

After the image is successfully migrated, deploy the ECS service:

```powershell
# Apply Terraform again to create the ECS service with the migrated image
cd C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe apply
```

## Step 4: Verify Deployment ✅

### Check ECS Service Status
```powershell
# Check ECS service status
aws ecs describe-services --cluster line_ods_terraform --services line_ods_test_svc_terraform --region ap-southeast-1

# Check running tasks
aws ecs list-tasks --cluster line_ods_terraform --service-name line_ods_test_svc_terraform --region ap-southeast-1
```

### Check Load Balancer
```powershell
# Get load balancer DNS name
aws elbv2 describe-load-balancers --names line-ods-test-terraform-nlb --region ap-southeast-1 --query 'LoadBalancers[0].DNSName' --output text
```

### Check Target Health
```powershell
# Get target group ARN from Terraform output
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe output target_group_arn

# Check target health using the ARN
aws elbv2 describe-target-health --target-group-arn <TARGET_GROUP_ARN> --region ap-southeast-1
```

## Configuration Summary 📋

### Container Configuration
- **Container Name**: `line_ods_test_terraform_cnr_godzooky_pg`
- **Port**: `25005` (Java application port)
- **Protocol**: `TCP`
- **Launch Type**: `Fargate`
- **Platform Version**: `1.4.0`

### Service Configuration
- **Service Name**: `line_ods_test_svc_terraform`
- **Desired Count**: `1`
- **Health Check Grace Period**: `250` seconds
- **Circuit Breaker**: Enabled with rollback
- **Public IP**: Disabled (private subnets)

### Load Balancer Configuration
- **Type**: Network Load Balancer
- **Port**: `25005`
- **Protocol**: `TCP`
- **Health Check**: TCP on port `25005`
- **Cross-Zone**: Disabled

## Troubleshooting 🔧

### Common Issues

1. **AWS Credentials Expired**
   ```powershell
   aws sts get-caller-identity
   # If expired, run: aws configure
   ```

2. **Docker Login Issues**
   ```powershell
   # Ensure AWS CLI is properly configured
   aws ecr get-login-password --region ap-southeast-1
   ```

3. **ECS Service Not Starting**
   ```powershell
   # Check service events
   aws ecs describe-services --cluster line_ods_terraform --services line_ods_test_svc_terraform --region ap-southeast-1 --query 'services[0].events'
   ```

4. **Target Health Issues**
   ```powershell
   # Check if container is listening on port 25005
   aws logs describe-log-groups --log-group-name-prefix "/ecs/line_ods_test_terraform_task_godzooky_pg"
   ```

### Health Check Validation

The application should:
- Listen on port `25005`
- Respond to TCP health checks
- Start within the 250-second grace period
- Be accessible from the load balancer subnets

## Next Steps 🎯

After successful deployment:

1. **Test Application Connectivity**
   - Use the NLB DNS name to connect to your Java application on port 25005
   
2. **Monitor Performance**
   - Check CloudWatch metrics for the ECS service and load balancer
   - Monitor container insights for detailed metrics

3. **Configure Autoscaling** (optional)
   - Set up ECS service autoscaling based on CPU/memory utilization

4. **Set up CI/CD** (future enhancement)
   - Configure automated deployment pipeline for image updates

## Resources Created 📦

- **ECR Repository**: For container image storage
- **ECS Cluster**: Container orchestration platform
- **ECS Task Definition**: Container runtime configuration  
- **ECS Service**: Service management and load balancer integration
- **Network Load Balancer**: Traffic distribution
- **Target Group**: Health checking and routing
- **CloudWatch Log Groups**: Application logging

## Important Notes ⚠️

- The container image must be available in the new ECR repository before the ECS service can start
- Ensure your Java application binds to `0.0.0.0:25005` inside the container
- The security group must allow traffic on port 25005
- Health checks are configured for TCP on port 25005

---

**Generated by Terraform Configuration**
- Configuration validated: ✅
- Ready for deployment: ✅
- Image migration required: ✅