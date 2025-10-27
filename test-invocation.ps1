# Test script to check invocation
Write-Host "MyInvocation.InvocationName: '$($MyInvocation.InvocationName)'"
Write-Host "MyInvocation.MyCommand.Name: '$($MyInvocation.MyCommand.Name)'"
Write-Host "Test condition: $($MyInvocation.InvocationName -notlike ".*")"

if ($MyInvocation.InvocationName -notlike ".*") {
    Write-Host "WOULD CALL MAIN FUNCTION"
} else {
    Write-Host "MAIN FUNCTION NOT CALLED"
}