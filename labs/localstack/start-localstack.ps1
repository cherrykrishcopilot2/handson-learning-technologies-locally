# Start the local AWS emulator from this folder's Compose configuration.
# Windows decrypts the token under the account that saved it.
[CmdletBinding()]
param(
    # Docker Desktop's Linux engine is the tested engine for this laptop.
    # Change this parameter if another laptop uses a different Docker context.
    [string]$DockerContext = 'desktop-linux'
)
# Stop PowerShell operations when a required step fails.
$ErrorActionPreference = 'Stop'
# Find the encrypted credential outside the repository and OneDrive.
$tokenPath = Join-Path $env:LOCALAPPDATA 'hands-on-learning\localstack\auth-token.clixml'
if (-not (Test-Path -LiteralPath $tokenPath)) {
    throw 'Save your developer token with the hidden-input command in LocalStack Teacher.md first.'
}
# Import the protected value. The source file must contain a SecureString.
$protectedToken = Import-Clixml -LiteralPath $tokenPath
if ($protectedToken -isnot [System.Security.SecureString]) {
    throw 'The credential file must contain a Windows SecureString.'
}
# Remember the process value so the script can restore it after startup.
$previousToken = $env:LOCALSTACK_AUTH_TOKEN
try {
    # Decrypt only for the Compose process. Never display the token.
    $env:LOCALSTACK_AUTH_TOKEN = [System.Net.NetworkCredential]::new('', $protectedToken).Password
    # Use an explicit file and project name. This targets only the storage lab.
    $composePath = Join-Path $PSScriptRoot 'compose.yaml'
    # Validate without printing the resolved configuration, which includes the token.
    & docker --context $DockerContext compose -f $composePath config --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Compose configuration validation failed.' }
    # Create or start the lab container. Download the pinned image if required.
    & docker --context $DockerContext compose -f $composePath up --detach
    if ($LASTEXITCODE -ne 0) { throw 'LocalStack container startup failed.' }
} finally {
    # Remove the temporary process value, or restore its previous value.
    $env:LOCALSTACK_AUTH_TOKEN = $previousToken
    $protectedToken.Dispose()
}
# Poll the local gateway. This check proves reachability, not storage correctness.
$deadline = [DateTime]::UtcNow.AddSeconds(90)
$ready = $false
while ([DateTime]::UtcNow -lt $deadline) {
    try {
        # Limit each HTTP request to three seconds.
        $null = Invoke-RestMethod -Uri 'http://127.0.0.1:4566/_localstack/health' -TimeoutSec 3
        $ready = $true
        break
    } catch {
        # Give startup another two seconds before retrying.
        Start-Sleep -Seconds 2
    }
}
if (-not $ready) { throw 'Gateway did not become ready within 90 seconds. Check activation and Docker capacity.' }
# Report only a non-secret status message.
Write-Output 'LocalStack gateway is reachable at http://127.0.0.1:4566. Run verify-storage.ps1 next.'
