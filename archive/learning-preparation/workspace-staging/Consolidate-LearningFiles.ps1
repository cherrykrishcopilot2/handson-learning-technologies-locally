# Move the named learning preparation artifacts into their private repository.
# This migration does not build images or change running lab resources.
[CmdletBinding()]
param(
    # Supply the original workspace and the existing learning repository.
    [Parameter(Mandatory)][string]$SourceRoot,
    [Parameter(Mandatory)][string]$LearningRoot
)
$ErrorActionPreference = 'Stop'
# Resolve both existing directories before constructing any move targets.
$sourceDirectory = (Resolve-Path -LiteralPath $SourceRoot).Path
$learningDirectory = (Resolve-Path -LiteralPath $LearningRoot).Path
# A trailing separator prevents a similarly named sibling from passing the boundary check.
$sourceBoundary = $sourceDirectory.TrimEnd('\') + '\'
$learningBoundary = $learningDirectory.TrimEnd('\') + '\'
if (-not (Test-Path -LiteralPath (Join-Path $learningDirectory '.git'))) {
    throw 'The destination must be the existing learning Git repository.'
}
# Each mapping is explicit. Do not merge directories or overwrite existing files.
$moves = @(
    @{ From = 'localstack-doc-staging'; To = 'archive\learning-preparation\localstack-doc-staging' },
    @{ From = 'architecture-doc-staging'; To = 'archive\learning-preparation\architecture-doc-staging' },
    @{ From = 'application-source-staging'; To = 'archive\learning-preparation\application-source-staging' },
    @{ From = 'tracebility-doc'; To = 'archive\workspace-traceability' },
    @{ From = 'task-tracebility-doc-skill.md'; To = 'docs\skills\task-tracebility-doc-skill.md' }
)
$inventory = @()
foreach ($move in $moves) {
    # Check all resolved absolute paths before moving any directory.
    $from = [System.IO.Path]::GetFullPath((Join-Path $sourceDirectory $move.From))
    $to = [System.IO.Path]::GetFullPath((Join-Path $learningDirectory $move.To))
    if (-not $from.StartsWith($sourceBoundary, [StringComparison]::OrdinalIgnoreCase) -or
        -not $to.StartsWith($learningBoundary, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'A move target is outside its intended root.'
    }
    if (-not (Test-Path -LiteralPath $from)) { throw "Source missing: $from" }
    if (Test-Path -LiteralPath $to) { throw "Destination already exists: $to" }
    $move.Source = $from
    $move.Destination = $to
    $item = Get-Item -LiteralPath $from -Force
    # Refuse actual links. OneDrive placeholder attributes alone are not directory links.
    if ($item.LinkType) { throw "Refuse linked source: $from" }
    $files = if ($item.PSIsContainer) { @(Get-ChildItem -LiteralPath $from -Recurse -File -Force) } else { @($item) }
    foreach ($file in $files) {
        if ($file.LinkType) { throw "Refuse linked file: $($file.FullName)" }
        # Credential files and nested Git metadata are outside this archive's scope.
        if ($file.Name -match '^\.env($|\.)|auth-token|\.(clixml|pem|key|pfx|p12)$' -or $file.FullName -match '[\\/]\.git[\\/]') {
            throw "Excluded credential or Git metadata file: $($file.FullName)"
        }
        $suffix = if ($item.PSIsContainer) { $file.FullName.Substring($from.Length).TrimStart('\') } else { '' }
        $relativeDestination = if ($suffix) { Join-Path $move.To $suffix } else { $move.To }
        # Preserve source hashes as evidence of a lossless move.
        $inventory += [pscustomobject]@{
            SourceRelative = $file.FullName.Substring($sourceBoundary.Length).Replace('\', '/')
            DestinationRelative = $relativeDestination.Replace('\', '/')
            OriginalSha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            Bytes = $file.Length
            GeneratedCache = $relativeDestination -match '[\\/]__pycache__[\\/]|\.pyc$'
        }
    }
}
# All sources and destinations have passed preflight. Use native PowerShell for every move.
foreach ($move in $moves) {
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $move.Destination) -Force
    Move-Item -LiteralPath $move.Source -Destination $move.Destination
}
foreach ($entry in $inventory) {
    # Verify every moved file before writing the manifest or reporting success.
    $file = Join-Path $learningDirectory $entry.DestinationRelative
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant() -ne $entry.OriginalSha256) {
        throw "Moved file hash mismatch: $file"
    }
}
# The manifest records original bytes. Later documentation repairs record their final hashes too.
$manifestPath = Join-Path $learningDirectory 'archive\learning-preparation\migration-manifest.json'
$inventory | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $manifestPath -Encoding utf8
Write-Output "Moved five named items and verified $($inventory.Count) file hashes. Generated Python cache remains ignored by Git."
