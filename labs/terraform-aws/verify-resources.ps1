# Run real API checks inside the existing LocalStack container.
# This helper verifies resources; Terraform remains their infrastructure owner.
[CmdletBinding()]
param(
    # Select read-only inspection, functional tests, a deliberate setting change, or absence checks.
    [ValidateSet('inspect', 'smoke', 'drift', 'absent')]
    [string]$Mode = 'inspect',
    # Match the Terraform root's prefix. Only this lab's names are inspected or changed.
    [string]$ResourcePrefix = 'order-processing-lab-tf',
    # Supply the queue visibility value expected after creation or repair, in seconds.
    [int]$ExpectedVisibilitySeconds = 30,
    # Use the same Linux engine as the existing Compose lab.
    [string]$DockerContext = 'desktop-linux'
)
# Stop if a required PowerShell operation fails.
$ErrorActionPreference = 'Stop'
# Find the one running container owned by the existing lab's Compose service.
$containerIds = @(& docker --context $DockerContext ps --filter 'label=com.docker.compose.project=order-processing-storage' --filter 'label=com.docker.compose.service=localstack' --format '{{.ID}}')
# Stop on Docker failure or an ambiguous/missing lab container.
if ($LASTEXITCODE -ne 0 -or $containerIds.Count -ne 1) {
    throw 'Expected one running LocalStack lab container. Start labs/localstack first.'
} # End container selection check.
# Read the helper beside this script and pass its text through standard input.
# The selected image's Python environment already includes boto3; no host AWS credentials are read.
Get-Content -LiteralPath (Join-Path $PSScriptRoot 'verify-resources.py') -Raw |
    & docker --context $DockerContext exec -i $containerIds[0] /opt/code/localstack/.venv/bin/python - --mode $Mode --prefix $ResourcePrefix --expected-visibility $ExpectedVisibilitySeconds
# Fail this helper if an API request or assertion failed inside the container.
if ($LASTEXITCODE -ne 0) {
    throw ('LocalStack API verification failed in mode: ' + $Mode)
} # End native-command result check.
