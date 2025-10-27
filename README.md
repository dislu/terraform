# Terraform AWS Infrastructure

This directory contains Terraform configuration files converted from AWS CLI JSON templates.

## Files Structure

- `main.tf` - Provider configuration and data sources
- `variables.tf` - Input variables for all resources
- `outputs.tf` - Output values from created resources
- `ecr.tf` - Amazon ECR repository configuration
- `ecs.tf` - Amazon ECS task definition configuration
- `load_balancer.tf` - Application/Network Load Balancer and Target Group configuration
- `terraform.tfvars.example` - Example variable values

## Original JSON Files Converted

The following AWS CLI JSON files have been converted to Terraform:

- `ecr_cli_skeleton.json` → `ecr.tf`
- `task_def_skeleton.json` → `ecs.tf`
- `loadbalancer_skeleton.json` → `load_balancer.tf`
- `targetGroup_cli_skeleton.json` → `load_balancer.tf`

## Usage

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Copy and customize variables:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your specific values
   ```

3. **Plan the deployment:**
   ```bash
   terraform plan
   ```

4. **Apply the configuration:**
   ```bash
   terraform apply
   ```

## Required Variables

Before running Terraform, make sure to set the following variables in `terraform.tfvars`:

### Essential Variables
- `aws_region` - AWS region for deployment
- `vpc_id` - VPC ID where resources will be created
- `subnets` - List of subnet IDs for load balancer
- `security_groups` - Security group IDs
- `task_family` - ECS task definition family name
- `container_name` - Name for the container
- `container_image` - Docker image URI

### Optional Variables
- `environment` - Environment name (default: "test")
- `project_name` - Project name (default: "Line_ODS")
- `load_balancer_type` - Type of load balancer (default: "network")
- `target_type` - Target group type (default: "ip")

## Resources Created

This Terraform configuration creates the following AWS resources:

1. **ECR Repository** - For storing Docker images
2. **ECS Task Definition** - For running containerized applications
3. **Network Load Balancer** - For load balancing traffic
4. **Target Group** - For health checking and routing
5. **Load Balancer Listener** - For accepting incoming connections

## Outputs

After successful deployment, Terraform will output:

- ECR repository URL and ARN
- Task definition ARN and family
- Load balancer DNS name and ARN
- Target group ARN
- Current AWS account ID and region

## Customization

### Adding Environment-Specific Configurations

You can create separate `.tfvars` files for different environments:

```bash
# Development
terraform apply -var-file="dev.tfvars"

# Staging
terraform apply -var-file="staging.tfvars"

# Production
terraform apply -var-file="prod.tfvars"
```

### Adding More Containers

To add more containers to the task definition, modify the `container_definitions` section in `ecs.tf` or extend the variables to support multiple containers.

### Adding More Listeners

Use the `additional_listeners` variable to add more listeners to the load balancer for different ports or protocols.

## Security Considerations

- Ensure IAM roles have minimal required permissions
- Use HTTPS/TLS for production workloads
- Enable CloudWatch logging for containers
- Review security group rules
- Enable ECR image scanning for vulnerability detection

## Cost Optimization

- Use appropriate instance types for ECS tasks
- Enable ECS Cluster Auto Scaling
- Set up ECR lifecycle policies to manage image retention
- Monitor and optimize resource utilization

## Troubleshooting

### Common Issues

1. **Subnet Configuration**: Ensure subnets are in different AZs for high availability
2. **Security Groups**: Verify security group rules allow required traffic
3. **IAM Permissions**: Check that execution and task roles have necessary permissions
4. **ECR Repository**: Ensure the repository exists and images are pushed

### Validation Commands

```bash
# Validate Terraform configuration
terraform validate

# Format Terraform files
terraform fmt

# Check state
terraform show

# List resources
terraform state list
```

## Migration Notes

This configuration was converted from AWS CLI JSON templates. Key differences:

- JSON arrays became Terraform lists
- JSON objects became Terraform maps or objects
- Dynamic configurations use Terraform's `dynamic` blocks
- Variables provide flexibility for different environments
- Output values for integration with other Terraform modules# terraform
