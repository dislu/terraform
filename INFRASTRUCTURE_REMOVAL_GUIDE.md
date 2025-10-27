# Infrastructure Removal Guide

## Overview 🗑️
This guide provides step-by-step instructions for safely removing all AWS infrastructure created by the Deploy-ECS-Automation.ps1 script. The cleanup process is designed to be safe, with multiple confirmation steps to prevent accidental resource deletion.

## ⚠️ Important Warnings

### **BEFORE YOU START**
- **This process is IRREVERSIBLE** - All data and configurations will be permanently lost
- **Billing Impact**: Resources will stop incurring charges after destruction
- **Downtime**: Applications will become unavailable immediately
- **Data Loss**: All container images, logs, and configurations will be deleted

### **Resources That Will Be Destroyed** 
- ✅ ECS Service (all running tasks will be terminated)
- ✅ ECS Cluster 
- ✅ ECR Repository and all container images
- ✅ Network Load Balancer
- ✅ Target Groups
- ✅ Task Definitions (all revisions)
- ✅ CloudWatch Log Groups (application logs)
- ✅ Security Groups (if not used by other resources)
- ✅ Terraform state files

## Cleanup Methods 🛠️

### **Method 1: Automated Cleanup (Recommended)**

#### **Safe Cleanup with Confirmations**
```powershell
# Navigate to terraform directory
cd "C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform"

# Run cleanup script with confirmations
.\Cleanup-Infrastructure.ps1
```

#### **Quick Force Cleanup (Dangerous!)**
```powershell
# Skip all confirmations - USE WITH EXTREME CAUTION
.\Cleanup-Infrastructure.ps1 -Force
```

#### **Dry Run (Test Mode)**
```powershell
# See what would be destroyed without making changes
.\Cleanup-Infrastructure.ps1 -DryRun
```

### **Method 2: Direct Script Execution**

#### **Using Deploy-ECS-Automation.ps1 Directly**
```powershell
# Safe destruction with confirmations
.\Deploy-ECS-Automation.ps1 -Destroy

# Force destruction without confirmations
.\Deploy-ECS-Automation.ps1 -Destroy -ForceDestroy

# Dry run to see what would be destroyed
.\Deploy-ECS-Automation.ps1 -Destroy -DryRun
```

### **Method 3: Manual Terraform Commands**

#### **Step-by-Step Manual Cleanup**
```powershell
# 1. Navigate to terraform directory
cd "C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform"

# 2. Initialize Terraform (if needed)
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe init

# 3. Plan destruction (see what will be destroyed)
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe plan -destroy

# 4. Execute destruction
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe destroy
```

## Step-by-Step Manual Process 📋

### **Pre-Cleanup Checklist**
1. ✅ **Backup Important Data**
   - Export any important application logs from CloudWatch
   - Save container images locally if needed for future use
   - Document any custom configurations

2. ✅ **Verify AWS Access**
   ```powershell
   aws sts get-caller-identity
   aws configure list
   ```

3. ✅ **Stop Application Traffic**
   - Update DNS to point away from the load balancer
   - Notify users of planned downtime

### **Cleanup Process Steps**

#### **Step 1: Stop ECS Service**
```powershell
# Scale service to 0 tasks (graceful shutdown)
aws ecs update-service --cluster line_ods_terraform --service line_ods_test_svc_terraform --desired-count 0 --region ap-southeast-1

# Wait for tasks to stop
aws ecs wait services-stable --cluster line_ods_terraform --services line_ods_test_svc_terraform --region ap-southeast-1
```

#### **Step 2: Backup Container Images (Optional)**
```powershell
# Get account ID
$ACCOUNT_ID = (aws sts get-caller-identity --query Account --output text)

# Pull and save image locally
docker pull $ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform_ecr_godzooky_pg:latest

# Save image to file (optional)
docker save $ACCOUNT_ID.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform_ecr_godzooky_pg:latest > godzooky_backup.tar
```

#### **Step 3: Execute Terraform Destroy**
```powershell
# Safe method with plan review
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe plan -destroy -out=destroy.tfplan
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe apply destroy.tfplan

# OR direct method
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe destroy -auto-approve
```

#### **Step 4: Clean Up Local Files**
```powershell
# Remove Terraform state files
Remove-Item -Path "terraform.tfstate*" -Force -ErrorAction SilentlyContinue
Remove-Item -Path "terraform.auto.tfvars" -Force -ErrorAction SilentlyContinue
Remove-Item -Path "*.tfplan" -Force -ErrorAction SilentlyContinue
Remove-Item -Path ".terraform.lock.hcl" -Force -ErrorAction SilentlyContinue

# Remove .terraform directory
Remove-Item -Path ".terraform" -Recurse -Force -ErrorAction SilentlyContinue

# Remove local Docker images
docker system prune -a --volumes -f
```

## Verification Steps ✅

### **Confirm Resources Are Destroyed**
```powershell
# Verify ECS resources are gone
aws ecs describe-clusters --clusters line_ods_terraform --region ap-southeast-1
aws ecs describe-services --cluster line_ods_terraform --services line_ods_test_svc_terraform --region ap-southeast-1

# Verify ECR repository is gone
aws ecr describe-repositories --repository-names line_ods_test_terraform_ecr_godzooky_pg --region ap-southeast-1

# Verify load balancer is gone
aws elbv2 describe-load-balancers --names line-ods-test-terraform-godzooky --region ap-southeast-1

# Verify target groups are gone  
aws elbv2 describe-target-groups --names Line-ODS-TEST-TG-terraform-godzooky --region ap-southeast-1
```

### **Expected Results (All Should Return "Not Found" Errors)**
- `ClusterNotFoundException` for ECS cluster
- `ServiceNotFoundException` for ECS service  
- `RepositoryNotFoundException` for ECR repository
- `LoadBalancerNotFound` for load balancer
- `TargetGroupNotFound` for target group

## Troubleshooting Common Issues 🔧

### **Problem: Terraform Destroy Fails**
```powershell
# Solution 1: Force unlock if state is locked
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe force-unlock <LOCK_ID>

# Solution 2: Import existing resources and retry
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe import aws_ecs_service.main arn:aws:ecs:region:account:service/cluster-name/service-name

# Solution 3: Manual cleanup of specific resources
aws ecs delete-service --cluster line_ods_terraform --service line_ods_test_svc_terraform --force --region ap-southeast-1
```

### **Problem: ECR Repository Won't Delete**
```powershell
# Solution: Empty repository first
aws ecr batch-delete-image --repository-name line_ods_test_terraform_ecr_godzooky_pg --image-ids imageTag=latest --region ap-southeast-1

# Then delete repository
aws ecr delete-repository --repository-name line_ods_test_terraform_ecr_godzooky_pg --force --region ap-southeast-1
```

### **Problem: Load Balancer Still Exists**
```powershell
# Solution: Check for remaining listeners and target groups
aws elbv2 describe-listeners --load-balancer-arn <LB_ARN> --region ap-southeast-1
aws elbv2 delete-listener --listener-arn <LISTENER_ARN> --region ap-southeast-1
```

## Cost Impact Analysis 💰

### **Immediate Cost Savings**
- ✅ **ECS Fargate**: ~$0.04048/vCPU/hour + $0.004445/GB/hour
- ✅ **Network Load Balancer**: ~$0.0225/hour + $0.006/LCU-hour  
- ✅ **ECR Storage**: ~$0.10/GB/month
- ✅ **CloudWatch Logs**: ~$0.50/GB ingested + $0.03/GB stored/month
- ✅ **Data Transfer**: Various rates depending on usage

### **Total Estimated Monthly Savings**: $50-200+ depending on usage

## Security Considerations 🔒

### **After Cleanup**
- ✅ All network access points are terminated
- ✅ No running compute resources
- ✅ No stored container images in ECR  
- ✅ No application logs (unless exported)
- ✅ Security groups may remain if used by other resources

### **Data Retention**
- ⚠️ **CloudWatch Logs**: Permanently deleted (export before cleanup if needed)
- ⚠️ **ECR Images**: Permanently deleted (backup locally if needed)
- ⚠️ **ECS Task Definitions**: Deregistered but may remain in history

## Post-Cleanup Actions ✅

1. **Verify Billing**
   - Check AWS Cost Explorer after 24 hours
   - Confirm no ongoing charges from destroyed resources

2. **Update Documentation**  
   - Update runbooks to reflect infrastructure removal
   - Update team knowledge base

3. **Clean Local Environment**
   - Remove deployment scripts if no longer needed
   - Clean up local Docker images and containers

## Emergency Rollback 🚨

### **If You Need to Restore Quickly**
1. **Redeploy Infrastructure**
   ```powershell
   .\Deploy-ECS-Automation.ps1 -SkipConfirmation
   ```

2. **Restore from Backup Images**
   ```powershell
   # Load from backup file
   docker load < godzooky_backup.tar
   
   # Push to new ECR repository
   docker push <new-account-id>.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform_ecr_godzooky_pg:latest
   ```

## Summary Commands 📝

### **Quick Reference**
```powershell
# SAFE CLEANUP (Recommended)
.\Cleanup-Infrastructure.ps1

# FORCE CLEANUP (Dangerous)  
.\Cleanup-Infrastructure.ps1 -Force

# DRY RUN (Test only)
.\Cleanup-Infrastructure.ps1 -DryRun

# DIRECT TERRAFORM
.\Deploy-ECS-Automation.ps1 -Destroy
```

---

**⚠️ Remember: Infrastructure removal is PERMANENT. Always backup important data before proceeding! ⚠️**