# 🗑️ QUICK INFRASTRUCTURE REMOVAL REFERENCE

## ⚡ ONE-COMMAND CLEANUP
```powershell
# Navigate to terraform directory and run:
.\Cleanup-Infrastructure.ps1
```

## 🚀 EXECUTION OPTIONS

### **Safe Mode (Recommended)**
```powershell
.\Cleanup-Infrastructure.ps1                    # With confirmations
.\Deploy-ECS-Automation.ps1 -Destroy           # Alternative method
```

### **Force Mode (⚠️ Dangerous)**
```powershell
.\Cleanup-Infrastructure.ps1 -Force            # No confirmations
.\Deploy-ECS-Automation.ps1 -Destroy -ForceDestroy
```

### **Test Mode**
```powershell
.\Cleanup-Infrastructure.ps1 -DryRun           # See what would be destroyed
.\Deploy-ECS-Automation.ps1 -Destroy -DryRun
```

## 📋 WHAT GETS DESTROYED

| Resource | Status | Impact |
|----------|---------|---------|
| 🗑️ ECS Service | ✅ Destroyed | App stops immediately |
| 🗑️ ECS Cluster | ✅ Destroyed | Container platform removed |
| 🗑️ ECR Repository | ✅ Destroyed | Container images deleted |
| 🗑️ Load Balancer | ✅ Destroyed | External access terminated |
| 🗑️ Target Groups | ✅ Destroyed | Health checks stopped |
| 🗑️ CloudWatch Logs | ✅ Destroyed | Application logs lost |
| 💰 **Cost Impact** | ✅ **~$50-200+/month savings** | **Immediate** |

## 🔍 VERIFICATION COMMANDS

```powershell
# Check if resources are gone (should return errors)
aws ecs describe-clusters --clusters line_ods_terraform --region ap-southeast-1
aws ecr describe-repositories --repository-names line_ods_test_terraform_ecr_godzooky_pg --region ap-southeast-1
aws elbv2 describe-load-balancers --names line-ods-test-terraform-godzooky --region ap-southeast-1
```

## 🚨 EMERGENCY COMMANDS

### **Manual Terraform Destroy**
```powershell
c:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\terraform.exe destroy -auto-approve
```

### **Force Delete ECS Service**
```powershell
aws ecs update-service --cluster line_ods_terraform --service line_ods_test_svc_terraform --desired-count 0 --region ap-southeast-1
aws ecs delete-service --cluster line_ods_terraform --service line_ods_test_svc_terraform --force --region ap-southeast-1
```

### **Force Delete ECR Repository**
```powershell
aws ecr batch-delete-image --repository-name line_ods_test_terraform_ecr_godzooky_pg --image-ids imageTag=latest --region ap-southeast-1
aws ecr delete-repository --repository-name line_ods_test_terraform_ecr_godzooky_pg --force --region ap-southeast-1
```

## ⚠️ SAFETY CHECKLIST

- [ ] **Backup container images** if needed
- [ ] **Export CloudWatch logs** if needed  
- [ ] **Stop application traffic** (update DNS)
- [ ] **Notify stakeholders** of downtime
- [ ] **Confirm AWS credentials** are working
- [ ] **Review destroy plan** before executing

## 🔄 QUICK REDEPLOY

```powershell
# If you need to recreate everything
.\Deploy-ECS-Automation.ps1 -SkipConfirmation
```

---

**⚠️ REMEMBER: DESTRUCTION IS PERMANENT! ⚠️**