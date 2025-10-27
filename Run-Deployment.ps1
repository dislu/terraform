# ===============================================================================
# QUICK ECS DEPLOYMENT SCRIPT - EXECUTION EXAMPLES
# ===============================================================================
# This script provides simple commands to execute the automated deployment

# Set execution policy (run as Administrator if needed)
# Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Navigate to the script directory
Set-Location "C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform"

Write-Host "=== ECS DEPLOYMENT AUTOMATION ===" -ForegroundColor Green
Write-Host ""
Write-Host "Available execution modes:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. FULL AUTOMATED DEPLOYMENT (Recommended):" -ForegroundColor Cyan
Write-Host "   .\Deploy-ECS-Automation.ps1" -ForegroundColor White
Write-Host ""
Write-Host "2. AUTOMATED WITH CONFIRMATION PROMPTS:" -ForegroundColor Cyan
Write-Host "   .\Deploy-ECS-Automation.ps1 -SkipConfirmation:$false" -ForegroundColor White
Write-Host ""
Write-Host "3. DRY RUN (Test without making changes):" -ForegroundColor Cyan
Write-Host "   .\Deploy-ECS-Automation.ps1 -DryRun" -ForegroundColor White
Write-Host ""
Write-Host "4. VERBOSE LOGGING:" -ForegroundColor Cyan
Write-Host "   .\Deploy-ECS-Automation.ps1 -LogLevel DEBUG" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Select execution mode (1-4) or press Enter for option 1"

switch ($choice) {
    "1" { 
        Write-Host "Executing full automated deployment..." -ForegroundColor Green
        .\Deploy-ECS-Automation.ps1 -SkipConfirmation
    }
    "2" { 
        Write-Host "Executing with confirmation prompts..." -ForegroundColor Green
        .\Deploy-ECS-Automation.ps1
    }
    "3" { 
        Write-Host "Executing dry run..." -ForegroundColor Green
        .\Deploy-ECS-Automation.ps1 -DryRun
    }
    "4" { 
        Write-Host "Executing with verbose logging..." -ForegroundColor Green
        .\Deploy-ECS-Automation.ps1 -LogLevel DEBUG -SkipConfirmation
    }
    default { 
        Write-Host "Executing full automated deployment (default)..." -ForegroundColor Green
        .\Deploy-ECS-Automation.ps1 -SkipConfirmation
    }
}

Write-Host ""
Write-Host "Deployment script execution completed!" -ForegroundColor Green
Write-Host "Check the log file for detailed output." -ForegroundColor Yellow