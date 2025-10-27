# SINGLE COMMAND EXECUTION - Copy and paste this into PowerShell
# Assumes AWS session is already configured

# Navigate to terraform directory and execute deployment
Set-Location "C:\Users\SiAr189\Downloads\terraform_1.9.7_windows_386\CloudFormation_Template\terraform"; .\Deploy-ECS-Automation.ps1 -SkipConfirmation