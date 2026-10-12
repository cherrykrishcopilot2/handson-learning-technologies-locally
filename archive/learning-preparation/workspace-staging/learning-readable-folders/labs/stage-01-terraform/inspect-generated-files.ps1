# This script creates readable copies of the Stage 1 plans and current state.
# It reads local files. It does not apply plans or change cluster resources.
# Terraform owns the original files. Keep the copies separate.

# Stop when a PowerShell operation fails.
$ErrorActionPreference = 'Stop'

# Use the directory that contains this script and the Stage 1 configuration.
$labPath = $PSScriptRoot

# Select the exact Terraform executable installed for this exercise.
$terraformExe = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'

# Stop if the required executable is absent.
if (!(Test-Path -LiteralPath $terraformExe)) {
    # Give the reader the required executable path.
    throw ('Terraform is absent: ' + $terraformExe)
} # End the executable check.

# Put readable plan copies in the visible plan folder.
$planInspectionPath = Join-Path $labPath 'Readable Files'

# Put state views and the commented state copy in a separate folder.
$stateInspectionPath = Join-Path $labPath 'Readable State Files'

# Create both output directories if they are absent.
New-Item -ItemType Directory -Path $planInspectionPath,$stateInspectionPath -Force | Out-Null

# Select the saved plans and state file that this exercise uses.
$sourceNames = @('create.tfplan', 'repair.tfplan', 'destroy.tfplan', 'terraform.tfstate')

# Prepare a map of checksums for the original files.
$sourceHashes = @{}

# Process each source file without applying or changing it.
foreach ($sourceName in $sourceNames) {
    # Build the full path to the source file.
    $sourcePath = Join-Path $labPath $sourceName

    # Skip a source file that the exercise has not created yet.
    if (!(Test-Path -LiteralPath $sourcePath)) {
        # Tell the reader which source file is not available.
        Write-Output ('Skipped absent source: ' + $sourceName)

        # Continue with the next source file.
        continue
    } # End the source file check.

    # Record the file checksum before reading its contents.
    $sourceHashes[$sourceName] = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash

    # Ask Terraform to display the file as text without terminal colors.
    # The chdir option selects the configuration directory and its installed provider.
    $readableLines = & $terraformExe ('-chdir=' + $labPath) show -no-color $sourcePath

    # A native command reports its exit code through LASTEXITCODE.
    if ($LASTEXITCODE -ne 0) {
        # Stop if Terraform could not read the source file.
        throw ('Terraform show failed: ' + $sourceName)
    } # End the native command check.

    # Select the plan folder as the default destination.
    $outputPath = $planInspectionPath

    # Select the state folder when the source is Terraform state.
    if ($sourceName -eq 'terraform.tfstate') {
        # Keep the state view separate from the plan views.
        $outputPath = $stateInspectionPath
    } # End the destination selection.

    # Give the copy a text filename that the editor can open.
    $textPath = Join-Path $outputPath ($sourceName + '.txt')

    # Explain that a saved plan is a past proposal.
    $snapshotNote = 'A saved plan is a past proposal. It does not describe current cluster state.'

    # Use a state explanation when the source is the current state file.
    if ($sourceName -eq 'terraform.tfstate') {
        # A state snapshot records stored values. It is not a new cluster query.
        $snapshotNote = 'This view describes stored state. It does not query the current cluster.'
    } # End the state source check.

    # Identify the copy as a view of a saved local file.
    $heading = @(
        'Readable view of: ' + $sourceName
        'This text file is for reading. Terraform cannot apply it.'
        $snapshotNote
        ''
    )

    # Write the heading and Terraform output as UTF-8 text.
    [IO.File]::WriteAllLines($textPath, [string[]]($heading + $readableLines), [Text.UTF8Encoding]::new($false))

    # Display the saved copy's path.
    Write-Output ('Saved readable copy: ' + $textPath)
} # End the source file loop.

# Create the commented copy only when a state snapshot is available.
if (Test-Path -LiteralPath (Join-Path $labPath 'terraform.tfstate')) {
    # Read the current state as text without changing it.
    $statePath = Join-Path $labPath 'terraform.tfstate'
    $stateText = [IO.File]::ReadAllText($statePath)

    # Add explanations for the fields present in this exercise's state file.
    $fieldNotes = @{
        version = 'State file format version. This number is separate from the Terraform executable version.'
        terraform_version = 'Terraform executable version that last wrote this state snapshot.'
        serial = 'State revision number. Terraform uses it to distinguish revisions within the same state history.'
        lineage = 'Identifier for this state history. This identifier is separate from the namespace identifier.'
        outputs = 'Stored output values. An empty object means this snapshot contains no output values.'
        resources = 'Stored managed resources. An empty list means this snapshot records no resources.'
        check_results = 'Stored check results. null means this snapshot contains no stored check results.'
    } # End the field explanation map.

    # Prepare a commented copy for the editor's JSON with Comments language mode.
    $annotatedLines = [Collections.Generic.List[string]]::new()

    # Identify this file as a learning copy rather than Terraform state.
    $annotatedLines.Add('// Learning copy only. Do not use this file as Terraform state.')
    $annotatedLines.Add('// Comments make this JSONC. Terraform state requires JSON without comments.')
    $annotatedLines.Add('// These values describe the local snapshot when this copy was generated.')

    # Process each line from the actual state snapshot.
    foreach ($line in ($stateText -split '\r?\n')) {
        # Identify a top-level field name at the start of the line.
        if ($line -match '^\s*"([^"]+)"\s*:') {
            # Read the field name captured by the expression.
            $fieldName = $Matches[1]

            # Add the relevant explanation when the field is known.
            if ($fieldNotes.ContainsKey($fieldName)) {
                # Use JSONC comment syntax in this learning copy.
                $annotatedLines.Add('  // ' + $fieldNotes[$fieldName])
            } # End the field explanation check.
        } # End the field name check.

        # Explain the start of the state object.
        if ($line -eq '{') {
            # An object contains named fields and their values.
            $annotatedLines.Add('// Start the state object.')
        } # End the object start check.

        # Explain the end of the state object.
        if ($line -eq '}') {
            # Close the state object after its final field.
            $annotatedLines.Add('// End the state object.')
        } # End the object end check.

        # Keep the original state line unchanged inside the learning copy.
        $annotatedLines.Add($line)
    } # End the state line loop.

    # Name the commented copy separately from the actual state.
    $annotatedPath = Join-Path $stateInspectionPath 'terraform.tfstate.explained.jsonc'

    # Save the commented copy as UTF-8 text.
    [IO.File]::WriteAllLines($annotatedPath, $annotatedLines.ToArray(), [Text.UTF8Encoding]::new($false))

    # Remove full comment lines only in memory to check the copied JSON.
    $uncommented = ($annotatedLines | Where-Object { $_ -notmatch '^\s*//' }) -join [Environment]::NewLine

    # Confirm that removing comments leaves the original state content.
    if ((($uncommented -split '\r?\n') -join "`n").TrimEnd() -cne (($stateText -split '\r?\n') -join "`n").TrimEnd()) {
        # Stop if the learning copy changed a state value.
        throw 'The learning copy does not match the original state.'
    } # End the copied content check.

    # Parse the copied JSON without modifying either file.
    $uncommented | ConvertFrom-Json | Out-Null

    # Display the commented copy's path.
    Write-Output ('Saved commented learning copy: ' + $annotatedPath)
} # End the state availability check.

# Verify that each original file still has its initial checksum.
foreach ($sourceName in $sourceHashes.Keys) {
    # Calculate the current checksum for the original file.
    $currentHash = (Get-FileHash -LiteralPath (Join-Path $labPath $sourceName) -Algorithm SHA256).Hash

    # Stop if an original plan or state file changed.
    if ($currentHash -ne $sourceHashes[$sourceName]) {
        # Report the unexpected change instead of overwriting a source file.
        throw ('Original file changed: ' + $sourceName)
    } # End the checksum comparison.
} # End the original file verification loop.

# Display the source verification result.
Write-Output 'PASS: all original plan and state checksums are unchanged.'
