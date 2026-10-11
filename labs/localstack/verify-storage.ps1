# Run storage checks inside the lab container. No host AWS CLI is required.
[CmdletBinding()]
param(
    # Select the same Docker context used by start-localstack.ps1.
    [string]$DockerContext = 'desktop-linux'
)
$ErrorActionPreference = 'Stop'
# Find only the container managed by this Compose project and service.
# This avoids resolving Compose configuration with a token a second time.
$containerIds = @(& docker --context $DockerContext ps --filter 'label=com.docker.compose.project=order-processing-storage' --filter 'label=com.docker.compose.service=localstack' --format '{{.ID}}')
if ($LASTEXITCODE -ne 0 -or $containerIds.Count -ne 1) {
    throw 'Expected one running storage lab container. Run start-localstack.ps1 first.'
}
# Send the Python learning exercise through standard input.
# Use the pinned image's Python environment, which contains the boto3 library.
Get-Content -LiteralPath (Join-Path $PSScriptRoot 'verify-storage.py') -Raw |
    & docker --context $DockerContext exec -i $containerIds[0] /opt/code/localstack/.venv/bin/python -
# A failed write, read or assertion must fail this PowerShell script too.
if ($LASTEXITCODE -ne 0) { throw 'LocalStack storage verification failed.' }
