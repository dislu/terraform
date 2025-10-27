# Test script to check syntax issue
$SOURCE_ECR_ACCOUNT = "276025912804"
$SOURCE_ECR_REGION = "ap-southeast-1"
$SOURCE_REPO_NAME = "line_ods_test_ecr_godzooky_pg"
$SOURCE_IMAGE_TAG = "latest"
$TARGET_REPO_NAME = "line_ods_test_terraform_ecr_godzooky_pg"
$TARGET_IMAGE_TAG = "latest"
$AWS_REGION = "ap-southeast-1"
$AccountId = "123456789012"

# Test the problematic lines
Write-Host "Testing variable syntax..."
Write-Host "Source: $SOURCE_ECR_ACCOUNT.dkr.ecr.$SOURCE_ECR_REGION.amazonaws.com/${SOURCE_REPO_NAME}:${SOURCE_IMAGE_TAG}"
Write-Host "Target: $AccountId.dkr.ecr.$AWS_REGION.amazonaws.com/${TARGET_REPO_NAME}:${TARGET_IMAGE_TAG}"
Write-Host "Test completed successfully!"