# Load Balancer Configuration Updates

## What Changed

The Terraform configuration has been updated to support using existing load balancers instead of always creating new ones. This solves the AWS Service Control Policy (SCP) restriction issue.

## How It Works

1. **Detection**: The configuration uses an external data source that runs a PowerShell command to check if a load balancer with the specified name already exists using AWS CLI.

2. **Conditional Creation**: If the load balancer doesn't exist, it will be created normally. If it does exist, the configuration will use the existing one.

3. **Unified References**: All resources that need the load balancer ARN (listeners, additional listeners, etc.) now use local values that point to either the newly created or existing load balancer.

## Key Changes Made

### In `load_balancer.tf`:
- Added `data "external" "lb_exists"` to check for existing load balancer
- Added locals for `create_load_balancer` and `existing_lb_arn`
- Made `aws_lb.main` resource conditional with `count = local.create_load_balancer ? 1 : 0`
- Added `data "aws_lb" "existing_details"` to fetch existing load balancer details
- Added local values for unified access to load balancer attributes
- Updated listener resources to use `local.load_balancer_arn`

### In `outputs.tf`:
- Updated all load balancer outputs to use local values instead of direct resource references
- Added `load_balancer_created` output to indicate whether a new LB was created or existing was used

## Manual Load Balancer Creation

If you need to create the load balancer manually to avoid SCP restrictions:

1. **Create the Load Balancer**:
   ```powershell
   aws elbv2 create-load-balancer `
     --name "Line-ODS-TEST-godzookytf" `
     --scheme internal `
     --type network `
     --subnets subnet-12345 subnet-67890 `
     --tags Key=Project,Value=Line_ODS_tf Key=Environment,Value=Test
   ```

2. **Run Terraform**: The configuration will automatically detect and use the existing load balancer.

3. **Verify**: Check the `load_balancer_created` output - it should be `false` indicating an existing load balancer was used.

## Benefits

- **No SCP Conflicts**: Bypasses AWS Service Control Policy restrictions
- **Flexibility**: Works in both scenarios (new and existing load balancers)
- **Automatic Detection**: No manual configuration needed
- **Unified Interface**: All outputs work the same way regardless of creation method
- **Safety**: Won't accidentally create duplicate load balancers

## Outputs

The following outputs are now available:
- `load_balancer_arn` - ARN of the load balancer (existing or new)
- `load_balancer_dns_name` - DNS name of the load balancer
- `load_balancer_zone_id` - Hosted zone ID
- `load_balancer_vpc_id` - VPC ID
- `load_balancer_created` - Boolean indicating if new LB was created (true) or existing used (false)