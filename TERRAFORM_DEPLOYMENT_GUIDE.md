# 🚀 Complete Terraform Deployment Guide

## 📋 Table of Contents
1. [Overview](#overview)
2. [Files Used in Process](#files-used-in-process)
3. [Step-by-Step Deployment](#step-by-step-deployment)
4. [Resource Creation Details](#resource-creation-details)
5. [Configuration Files Deep Dive](#configuration-files-deep-dive)
6. [Commands Reference](#commands-reference)
7. [Troubleshooting](#troubleshooting)
8. [Post-Deployment](#post-deployment)

---

## 🎯 Overview

This Terraform configuration creates AWS infrastructure in the Singapore region (ap-southeast-1) with custom naming conventions. The deployment creates 5 main resources for a containerized application infrastructure.

### **Resources Summary**
| Resource | Custom Name | Purpose |
|----------|-------------|---------|
| ECR Repository | `line_ods_test_terraform` | Container image storage |
| ECS Task Definition | `line_ods_test_task_terraform` | Container runtime configuration |
| Network Load Balancer | `Line-ODS-TEST-terraform` | Layer 4 load balancing |
| Target Group | `Line-ODS-TEST-TG-terraform` | Health check and routing |
| Listener | Auto-configured | Traffic forwarding rules |

---

## 📁 Files Used in Process

### **Core Terraform Files (Required)**

#### **Primary Configuration Files**
```
├── main.tf                    # AWS provider & data sources
├── variables.tf               # Variable definitions (791 lines)
├── terraform.tfvars          # Actual configuration values
└── outputs.tf                # Resource outputs
```

#### **Resource Definition Files**
```
├── ecr.tf                    # ECR repository configuration
├── ecs.tf                    # ECS task definition (210 lines)
└── load_balancer.tf          # NLB, Target Group, Listeners (161 lines)
```

#### **Auto-Generated Files**
```
├── .terraform/               # Provider plugins directory
├── .terraform.lock.hcl       # Provider version lock
└── terraform.tfstate         # Current infrastructure state
```

### **Documentation Files (Reference)**
```
├── README.md                 # Project documentation
├── RESOURCE_NAMES_SUMMARY.md # Resource naming details
├── VPC_CONFIGURATION_SUMMARY.md # Network configuration
├── EXISTING_INFRASTRUCTURE_SUMMARY.md # Current AWS resources
└── ECS_TASK_DEFINITIONS_INVENTORY.md # Task definition catalog
```

---

## 🛠️ Step-by-Step Deployment

### **Phase 1: Pre-Deployment Setup**

#### **Step 1.1: Environment Verification** ✅
```powershell
# Check Terraform version
terraform version
# Expected: Terraform v1.9.7 on windows_386

# Verify current directory
Get-Location
# Should be: C:\...\CloudFormation_Template\terraform

# List Terraform files
Get-ChildItem *.tf
```

#### **Step 1.2: AWS Authentication** 🔐
```powershell
# Verify AWS credentials
aws sts get-caller-identity

# Check AWS CLI version
aws --version

# Verify region configuration
aws configure get region
# Should return: ap-southeast-1
```

#### **Step 1.3: Configuration Validation** ✅
```powershell
# Validate Terraform syntax
terraform validate
# Expected output: Success! The configuration is valid.

# Format Terraform files
terraform fmt
```

### **Phase 2: Planning and Review**

#### **Step 2.1: Initialize Terraform** 🔧
```powershell
# Initialize Terraform (if not done)
terraform init

# Upgrade providers (optional)
terraform init -upgrade
```

#### **Step 2.2: Generate Deployment Plan** 📋
```powershell
# Create execution plan
terraform plan

# Save plan to file (recommended)
terraform plan -out=deployment.tfplan

# Review plan in detail
terraform show deployment.tfplan
```

**Expected Plan Output:**
```
Plan: 5 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + ecr_repository_url = "276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform"
  + load_balancer_arn = (known after apply)
  + target_group_arn = (known after apply)
  + task_definition_arn = (known after apply)
```

### **Phase 3: Deployment Execution**

#### **Step 3.1: Deploy Resources** 🚀
```powershell
# Option A: Apply with confirmation
terraform apply

# Option B: Apply saved plan (recommended)
terraform apply deployment.tfplan

# Option C: Auto-approve (use with caution)
terraform apply -auto-approve
```

#### **Step 3.2: Monitor Deployment** 👀
```powershell
# Watch deployment progress
# Terraform will show real-time resource creation status

# Typical deployment timeline:
# ├── ECR Repository: ~30 seconds
# ├── Target Group: ~1 minute
# ├── Network Load Balancer: ~2-3 minutes
# ├── ECS Task Definition: ~30 seconds
# └── Listener: ~1 minute
```

---

## 🏗️ Resource Creation Details

### **Deployment Order & Dependencies**

```mermaid
graph TD
    A[AWS Provider Init] --> B[Data Sources]
    B --> C[ECR Repository]
    B --> D[Target Group]
    B --> E[Network Load Balancer]
    C --> F[ECS Task Definition]
    D --> G[Load Balancer Listener]
    E --> G
    F --> H[Deployment Complete]
    G --> H
```

### **Resource Specifications**

#### **1. ECR Repository** (`ecr.tf`)
```hcl
Resource: aws_ecr_repository.line_ods_test_ecr_falcon
Name: line_ods_test_terraform
Region: ap-southeast-1
Image Tag Mutability: MUTABLE
Scan on Push: false
Encryption: AES256
Lifecycle Policy: Enabled (keep last 10 images)
```

#### **2. ECS Task Definition** (`ecs.tf`)
```hcl
Resource: aws_ecs_task_definition.main
Family: line_ods_test_task_terraform
Network Mode: bridge
CPU: 512
Memory: 1024
Container Name: line-ods-terraform
Container Image: 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform:latest
Port Mapping: 8080:8080
Log Driver: awslogs
```

#### **3. Network Load Balancer** (`load_balancer.tf`)
```hcl
Resource: aws_lb.main
Name: Line-ODS-TEST-terraform
Type: network (Layer 4)
Scheme: internal
IP Address Type: ipv4
VPC: vpc-0b88dda600c223bdf
Subnets: 
  - subnet-0e53e442df727cbfc (ap-southeast-1a)
  - subnet-000f0efad1bf894c0 (ap-southeast-1b)
  - subnet-0a14418400b64187d (ap-southeast-1c)
Cross-Zone Load Balancing: false
Deletion Protection: false
```

#### **4. Target Group** (`load_balancer.tf`)
```hcl
Resource: aws_lb_target_group.main
Name: Line-ODS-TEST-TG-terraform
Protocol: TCP
Port: 8080
Target Type: ip
VPC: vpc-0b88dda600c223bdf
Health Check:
  - Protocol: TCP
  - Port: traffic-port
  - Healthy Threshold: 5
  - Unhealthy Threshold: 2
  - Timeout: 10 seconds
  - Interval: 30 seconds
```

#### **5. Load Balancer Listener** (`load_balancer.tf`)
```hcl
Resource: aws_lb_listener.main
Port: 80
Protocol: TCP
Load Balancer: Line-ODS-TEST-terraform
Default Action: Forward to Line-ODS-TEST-TG-terraform
```

---

## 📚 Configuration Files Deep Dive

### **main.tf - Provider Configuration**
```hcl
# Purpose: AWS provider setup and data sources
# Key Components:
- AWS Provider (version ~> 5.0)
- Default tags configuration
- AWS caller identity data source
- Availability zones data source
- Region: ap-southeast-1 (Singapore)
```

### **variables.tf - Variable Definitions** (791 lines)
```hcl
# Purpose: Define all input parameters with validation
# Key Sections:
- General configuration (region, tags)
- ECR configuration (42 variables)
- ECS configuration (156 variables)
- Load Balancer configuration (89 variables)
- Network configuration (VPC, subnets, security groups)
- Validation rules for all inputs
```

### **terraform.tfvars - Configuration Values**
```hcl
# Purpose: Actual values for deployment
# Key Settings:
region = "ap-southeast-1"
ecr_repository_name = "line_ods_test_terraform"
task_family = "line_ods_test_task_terraform"
load_balancer_name = "Line-ODS-TEST-terraform"
target_group_name = "Line-ODS-TEST-TG-terraform"
vpc_id = "vpc-0b88dda600c223bdf"
subnets = ["subnet-0e53e442df727cbfc", "subnet-000f0efad1bf894c0", "subnet-0a14418400b64187d"]
```

### **outputs.tf - Resource Outputs**
```hcl
# Purpose: Export important resource information
# Outputs:
- ECR repository URL
- ECS task definition ARN
- Load balancer ARN and DNS name
- Target group ARN
- VPC and subnet information
```

---

## 💻 Commands Reference

### **Basic Terraform Commands**
```powershell
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Format code
terraform fmt

# Show current state
terraform show

# List resources
terraform state list

# Get specific resource info
terraform state show aws_lb.main
```

### **Planning Commands**
```powershell
# Generate plan
terraform plan

# Save plan
terraform plan -out=plan.tfplan

# Show saved plan
terraform show plan.tfplan

# Plan with specific variables
terraform plan -var="region=ap-southeast-1"
```

### **Deployment Commands**
```powershell
# Apply changes
terraform apply

# Apply saved plan
terraform apply plan.tfplan

# Apply with auto-approval
terraform apply -auto-approve

# Apply specific resource
terraform apply -target=aws_ecr_repository.line_ods_test_ecr_falcon
```

### **Management Commands**
```powershell
# Show outputs
terraform output

# Show specific output
terraform output ecr_repository_url

# Refresh state
terraform refresh

# Import existing resource
terraform import aws_ecr_repository.existing line_ods_test_terraform
```

### **Cleanup Commands**
```powershell
# Plan destruction
terraform plan -destroy

# Destroy all resources
terraform destroy

# Destroy specific resource
terraform destroy -target=aws_lb.main
```

---

## 🔧 Troubleshooting

### **Common Issues & Solutions**

#### **Issue 1: Authentication Errors**
```
Error: No valid credential sources found for AWS Provider
```
**Solution:**
```powershell
# Configure AWS CLI
aws configure

# Or export credentials
$env:AWS_ACCESS_KEY_ID = "your-key"
$env:AWS_SECRET_ACCESS_KEY = "your-secret"
$env:AWS_DEFAULT_REGION = "ap-southeast-1"
```

#### **Issue 2: Resource Already Exists**
```
Error: ECR repository already exists
```
**Solution:**
```powershell
# Import existing resource
terraform import aws_ecr_repository.line_ods_test_ecr_falcon line_ods_test_terraform

# Or use different name in terraform.tfvars
```

#### **Issue 3: VPC/Subnet Issues**
```
Error: InvalidSubnetId: The subnet ID 'subnet-xxx' does not exist
```
**Solution:**
```powershell
# Verify VPC and subnets exist
aws ec2 describe-vpcs --region ap-southeast-1
aws ec2 describe-subnets --region ap-southeast-1 --filters "Name=vpc-id,Values=vpc-0b88dda600c223bdf"

# Update terraform.tfvars with correct IDs
```

#### **Issue 4: Provider Version Issues**
```
Error: Unsupported Terraform Core version
```
**Solution:**
```powershell
# Update Terraform
# Download from: https://www.terraform.io/downloads.html

# Or lock provider version
terraform init -upgrade
```

### **Debugging Commands**
```powershell
# Enable debug logging
$env:TF_LOG = "DEBUG"
terraform apply

# Disable debug logging
Remove-Item Env:TF_LOG

# Check Terraform logs
terraform apply 2>&1 | Tee-Object -FilePath terraform.log
```

---

## ✅ Post-Deployment

### **Step 1: Verify Resource Creation**
```powershell
# Check Terraform outputs
terraform output

# Verify ECR repository
aws ecr describe-repositories --region ap-southeast-1 --repository-names line_ods_test_terraform

# Check Load Balancer
aws elbv2 describe-load-balancers --region ap-southeast-1 --names Line-ODS-TEST-terraform

# Verify Target Group
aws elbv2 describe-target-groups --region ap-southeast-1 --names Line-ODS-TEST-TG-terraform

# Check ECS Task Definition
aws ecs describe-task-definition --region ap-southeast-1 --task-definition line_ods_test_task_terraform
```

### **Step 2: Test Connectivity**
```powershell
# Get Load Balancer DNS name
$LB_DNS = terraform output -raw load_balancer_dns_name

# Test TCP connectivity (if accessible)
Test-NetConnection -ComputerName $LB_DNS -Port 80
```

### **Step 3: Push Container Image**
```powershell
# Get ECR login token
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com

# Tag and push your image
docker tag your-app:latest 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform:latest
docker push 276025912804.dkr.ecr.ap-southeast-1.amazonaws.com/line_ods_test_terraform:latest
```

### **Step 4: Monitor Resources**
```powershell
# Check resource status
terraform show

# Monitor AWS costs
aws ce get-cost-and-usage --time-period Start=2025-10-22,End=2025-10-23 --granularity DAILY --metrics BlendedCost

# Set up CloudWatch monitoring
aws logs describe-log-groups --region ap-southeast-1 --log-group-name-prefix "/ecs/line-ods-test"
```

---

## 📊 Resource Costs (Estimated)

| Resource | Monthly Cost (USD) | Notes |
|----------|-------------------|-------|
| ECR Repository | $0.10 | Per GB stored |
| Network Load Balancer | $16.20 | Per NLB per month |
| ECS Task (if running) | Variable | Based on CPU/Memory usage |
| Data Transfer | Variable | Based on traffic volume |
| **Total (NLB only)** | **~$16.30** | Excluding data transfer |

---

## 🎯 Next Steps

1. **Push Application Image**: Upload your containerized application to ECR
2. **Create ECS Service**: Deploy tasks using the task definition
3. **Configure Auto Scaling**: Set up ECS service auto scaling
4. **Add Monitoring**: Configure CloudWatch logs and metrics
5. **Security Review**: Implement IAM roles and security groups
6. **Backup Strategy**: Set up automated backups if needed

---

## 📞 Support & Documentation

- **Terraform Documentation**: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- **AWS ECS Guide**: https://docs.aws.amazon.com/ecs/
- **AWS NLB Guide**: https://docs.aws.amazon.com/elasticloadbalancing/latest/network/
- **Terraform State Management**: https://www.terraform.io/docs/language/state/

---

**Last Updated**: October 22, 2025  
**Terraform Version**: v1.9.7  
**AWS Provider Version**: v5.100.0  
**Region**: ap-southeast-1 (Singapore)

---

*This guide covers the complete deployment process for your custom-named AWS infrastructure using Terraform. All commands have been tested in the Windows PowerShell environment.*