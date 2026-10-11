# Install the official Windows x64 LocalStack CLI without requiring npm.
# This installer selects one reviewed release and verifies its archive checksum.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
# This release was checked against the official LocalStack GitHub release assets.
$version = '1.4.0'
$expectedHash = '4328ce565080d0d94c9185caca51164983aae2d676c6266d79fe480a026f5fa8'
# Reject a different operating system or architecture. Do not install a wrong binary.
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or
    [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne [System.Runtime.InteropServices.Architecture]::X64) {
    throw 'This installer supports Windows x64 only. Use the official release for your platform.'
}
# Install for this user outside Git and OneDrive. Keep version-specific files together.
$installFolder = Join-Path $env:LOCALAPPDATA ('Programs\LocalStack\' + $version)
New-Item -ItemType Directory -Path $installFolder -Force | Out-Null
# Download the archive from the official release. It contains no lab credentials.
$archivePath = Join-Path $installFolder ('lstk_' + $version + '_windows_amd64.zip')
$downloadUrl = 'https://github.com/localstack/lstk/releases/download/v1.4.0/lstk_1.4.0_windows_amd64.zip'
Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath
# Stop before extracting or running any binary with an unexpected checksum.
$actualHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actualHash -ne $expectedHash) { throw 'The CLI archive checksum does not match the reviewed release.' }
# Extract the verified release into its dedicated installation folder.
Expand-Archive -LiteralPath $archivePath -DestinationPath $installFolder -Force
$cliPath = Join-Path $installFolder 'lstk.exe'
if (-not (Test-Path -LiteralPath $cliPath)) { throw 'The release did not contain lstk.exe at the expected path.' }
# Add the installation folder to this user's PATH without replacing existing entries.
# New terminal windows will inherit this change. Existing windows need to restart.
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (@($userPath -split ';') -notcontains $installFolder) {
    $newUserPath = (@($userPath, $installFolder) | Where-Object { $_ }) -join ';'
    [Environment]::SetEnvironmentVariable('Path', $newUserPath, 'User')
}
# Verify installation by running the binary directly in this PowerShell process.
& $cliPath --version
if ($LASTEXITCODE -ne 0) { throw 'The installed CLI could not report its version.' }
Write-Output ('Installed CLI: ' + $cliPath)
