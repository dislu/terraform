# AWS Infrastructure Monthly Cost Analysis

## 💰 **Total Monthly Cost Estimation**

**Region**: ap-southeast-1 (Singapore)  
**Date**: October 22, 2025  
**Configuration**: Fargate + Network Load Balancer + ECR + Supporting Services

---

## 📊 **Resource-by-Resource Cost Breakdown**

### **1. Amazon ECR (Elastic Container Registry)**
```
Service: ECR Repository Storage
Resource: line_ods_test_terraform
Pricing: $0.10 per GB per month

Estimated Usage:
- Base repository: ~0.1 GB
- Container images: ~0.5 GB (estimated)
- Total storage: ~0.6 GB

Monthly Cost: 0.6 GB × $0.10 = $0.06/month
```

### **2. Network Load Balancer (NLB)**
```
Service: Elastic Load Balancing (Network Load Balancer)
Resource: Line-ODS-TEST-terraform
Pricing: $0.0225 per hour (ap-southeast-1)

Calculation:
- Hours per month: 730
- Base cost: 730 × $0.0225 = $16.43/month

Load Balancer Capacity Units (LCU):
- New connections: ~25 per second = ~65,700,000/month
- Active connections: ~3,000 concurrent
- Data processed: ~1 GB/hour = ~730 GB/month
- Rule evaluations: ~1 per request

LCU Usage (highest dimension):
- Connection LCU: 65,700,000 ÷ 800,000 = ~82 LCU
- Throughput LCU: 730 GB ÷ 1,000 GB = ~1 LCU  
- Active connections: 3,000 ÷ 100,000 = ~0.03 LCU

LCU Cost: 82 LCU × 730 hours × $0.008 = $478.72/month

Total NLB Cost: $16.43 + $478.72 = $495.15/month
```

### **3. AWS Fargate**
```
Service: ECS Fargate
Resource: line_ods_test_task_terraform
Configuration: 0.5 vCPU, 1 GB Memory

Pricing (ap-southeast-1):
- vCPU: $0.04656 per vCPU per hour
- Memory: $0.00511 per GB per hour

Per Task Cost:
- CPU: 0.5 vCPU × $0.04656 = $0.02328/hour
- Memory: 1 GB × $0.00511 = $0.00511/hour  
- Total per task: $0.02839/hour

Monthly Cost (1 task, 730 hours):
730 × $0.02839 = $20.72/month

Scaling Scenarios:
- 2 tasks: $41.44/month
- 3 tasks: $62.16/month
- 5 tasks: $103.60/month
```

### **4. VPC & Networking**
```
Service: VPC, Subnets, Security Groups
Resources: 
- VPC: vpc-0b88dda600c223bdf (existing)
- Subnets: 3 subnets (existing)  
- Security Group: sg-0b8f188e90955d51f (existing)

Cost: $0.00/month (using existing resources)
```

### **5. CloudWatch Logs (Optional)**
```
Service: CloudWatch Logs
Resource: ECS Container Logs
Pricing: $0.50 per GB ingested

Estimated Usage:
- Log generation: ~100 MB/day
- Monthly ingestion: ~3 GB
- Storage (first 5 GB free): $0.00
- Ingestion cost: 3 GB × $0.50 = $1.50/month

Monthly Cost: $1.50/month
```

### **6. Data Transfer**
```
Service: Data Transfer
Type: Regional data transfer

Scenarios:
- Internal VPC traffic: Free
- Internet outbound (first 1 GB): Free
- Internet outbound (>1 GB): $0.09 per GB

Estimated Usage:
- Internal traffic: 10 GB/month (Free)
- Internet outbound: 5 GB/month
- Chargeable: 4 GB × $0.09 = $0.36/month

Monthly Cost: $0.36/month
```

---

## 💳 **Total Monthly Cost Summary**

### **Base Infrastructure (1 Fargate Task):**
| Resource | Monthly Cost | Details |
|----------|-------------|---------|
| **ECR Repository** | $0.06 | Container image storage |
| **Network Load Balancer** | $495.15 | NLB + LCU charges |
| **Fargate (1 task)** | $20.72 | 0.5 vCPU, 1 GB RAM |
| **CloudWatch Logs** | $1.50 | Container logging |
| **Data Transfer** | $0.36 | Outbound internet traffic |
| **VPC/Networking** | $0.00 | Using existing resources |
| **TOTAL** | **$517.79** | **Per month** |

### **Scaling Scenarios:**
| Tasks | Fargate Cost | **Total Monthly** |
|-------|-------------|------------------|
| **1 task** | $20.72 | **$517.79** |
| **2 tasks** | $41.44 | **$538.51** |
| **3 tasks** | $62.16 | **$559.23** |
| **5 tasks** | $103.60 | **$600.67** |
| **10 tasks** | $207.20 | **$704.07** |

---

## 📈 **Cost Optimization Strategies**

### **1. Reduce Load Balancer Costs (Biggest Impact)**
```
Current NLB Cost: $495.15/month

Optimization Options:
a) Use Application Load Balancer (ALB): ~$16.20/month base cost
b) Reduce LCU usage with connection pooling
c) Consider CloudFront for static content

Potential Savings: $300-400/month
```

### **2. Optimize Fargate Configuration**
```
Current: 0.5 vCPU, 1 GB = $20.72/month per task

Alternative Configurations:
- 0.25 vCPU, 0.5 GB = $10.36/month per task (50% savings)
- Spot pricing: 50-70% discount on Fargate costs
- Reserved capacity: Up to 50% savings with committed usage

Potential Savings: $5-15/month per task
```

### **3. Storage & Transfer Optimization**
```
ECR Lifecycle Policies:
- Keep only last 10 images: Reduce storage to ~$0.03/month
- Use image compression: Reduce transfer costs

CloudWatch Logs:
- Log retention policies: Reduce long-term storage costs
- Log filtering: Send only error logs to CloudWatch

Potential Savings: $1-2/month
```

---

## 🎯 **Cost-Optimized Alternative Architecture**

### **Recommended Changes:**
1. **Switch to Application Load Balancer (ALB)**
   - Cost: ~$16.20/month (vs $495.15 for NLB)
   - Savings: ~$479/month
   - Trade-off: Layer 7 instead of Layer 4

2. **Right-size Fargate Tasks**
   - Use 0.25 vCPU, 0.5 GB for lightweight workloads
   - Implement auto-scaling based on metrics
   - Consider Fargate Spot for dev/test environments

3. **Implement CDN**
   - Add CloudFront for static content
   - Reduce data transfer costs
   - Improve performance

### **Optimized Monthly Cost:**
| Resource | Optimized Cost | Current Cost | Savings |
|----------|---------------|-------------|---------|
| **Load Balancer (ALB)** | $16.20 | $495.15 | $478.95 |
| **Fargate (optimized)** | $10.36 | $20.72 | $10.36 |
| **Other services** | $1.92 | $1.92 | $0.00 |
| **TOTAL** | **$28.48** | **$517.79** | **$489.31** |

---

## 📊 **Annual Cost Projection**

### **Current Architecture:**
- **Monthly**: $517.79
- **Annual**: $6,213.48

### **Optimized Architecture:**
- **Monthly**: $28.48  
- **Annual**: $341.76
- **Annual Savings**: $5,871.72

---

## 🔍 **Cost Monitoring Recommendations**

### **1. Set Up AWS Cost Alerts**
```bash
# Create billing alert for $50/month threshold
aws cloudwatch put-metric-alarm \
  --alarm-name "Monthly-Cost-Alert" \
  --alarm-description "Alert when monthly costs exceed $50" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 86400 \
  --evaluation-periods 1 \
  --threshold 50 \
  --comparison-operator GreaterThanThreshold
```

### **2. Use AWS Cost Explorer**
- Monitor daily spending trends
- Identify cost spikes
- Analyze usage patterns by service

### **3. Implement Resource Tagging**
```hcl
# Add to all resources
tags = {
  Environment = "test"
  Project     = "line-ods"
  CostCenter  = "engineering"
  Owner       = "terraform"
}
```

---

## ⚡ **Quick Cost Reduction Actions**

### **Immediate (No Architecture Change):**
1. **Enable ECR Lifecycle Policies**: Save $0.03/month
2. **Set CloudWatch Log Retention**: Save $0.50/month
3. **Use Fargate Spot**: Save 50-70% on compute costs

### **Short-term (Minor Changes):**
1. **Switch to ALB**: Save ~$479/month
2. **Right-size Fargate tasks**: Save $5-15/month per task
3. **Implement auto-scaling**: Reduce idle time costs

### **Long-term (Architecture Review):**
1. **Consider ECS on EC2**: Potentially lower costs for steady workloads
2. **Implement caching layer**: Reduce compute and transfer costs
3. **Use Reserved Instances**: Long-term savings for predictable workloads

---

## 💡 **Key Takeaways**

### 🎯 **Current Infrastructure Cost:**
- **Total Monthly**: **$517.79**
- **Primary Cost Driver**: Network Load Balancer (95.6% of total cost)
- **Fargate Impact**: Only 4% of total monthly cost

### 🎯 **Optimization Opportunity:**
- **Potential Monthly Savings**: Up to $489 (94.5% reduction)
- **Main Action**: Switch from NLB to ALB if Layer 7 features are acceptable
- **Secondary Actions**: Right-size Fargate tasks and implement cost monitoring

### 🎯 **Recommendation:**
Consider switching to **Application Load Balancer (ALB)** unless you specifically need Layer 4 (TCP) load balancing features of the Network Load Balancer.

---

**Note**: Costs are estimates based on AWS pricing as of October 2025 and assumed usage patterns. Actual costs may vary based on real-world usage, data transfer volumes, and AWS pricing changes.