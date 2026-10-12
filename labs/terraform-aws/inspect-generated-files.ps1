# This script creates readable copies of the local AWS lab plans and current state.
# It reads local files. It does not apply plans or change cluster resources.
# Terraform owns the original files. Keep the copies separate.

# Stop when a PowerShell operation fails.
$ErrorActionPreference = 'Stop'

# Use the directory that contains this script and the AWS lab configuration.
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
$sourceNames = @('create.tfplan', 'repair.tfplan', 'destroy.tfplan', 'recreate.tfplan', 'terraform.tfstate')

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
    $snapshotNote = 'A saved plan is a past proposal. It does not describe current LocalStack resource state.'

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
        lineage = 'Identifier for this state history. This identifier is separate from the AWS resource identifier.'
        outputs = 'Stored output values. An empty object means this snapshot contains no output values.'
        resources = 'Stored managed resources. An empty list means this snapshot records no resources.'
        check_results = 'Stored check results. null means this snapshot contains no stored check results.'

        # These notes explain AWS resource records inside the original state.
        module = 'Terraform module address containing this resource.'
        mode = 'managed means Terraform controls the declared resource settings.'
        type = 'Type in this enclosing object: resource type, output value type or DynamoDB key type.'
        name = 'Name in this enclosing object: resource-record names are Terraform names; attributes.name is a service object name.'
        provider = 'Provider configuration address associated with the resource.'
        instances = 'Recorded resource instances and their stored attributes.'
        attributes = 'Provider-recorded fields for this AWS-style resource.'
        id = 'Provider identity: bucket name, table name or queue URL, depending on the resource type.'
        arn = 'Amazon Resource Name for this emulated resource; not proof of a real AWS deployment.'
        bucket = 'Configured S3 bucket name.'
        hash_key = 'DynamoDB partition-key field that identifies an item.'
        billing_mode = 'Emulated table capacity setting. PAY_PER_REQUEST means on-demand capacity.'
        visibility_timeout_seconds = 'Seconds a received SQS message remains hidden from other receivers.'
        message_retention_seconds = 'Seconds SQS retains an unprocessed message.'
        tags = 'Descriptive labels requested by this module.'
        tags_all = 'Effective provider-recorded tags, including provider defaults when configured.'
        schema_version = 'Provider resource schema version; not the Terraform executable version.'
        sensitive_attributes = 'Paths marked sensitive by Terraform; an empty list does not make state public.'
        dependencies = 'Recorded dependency addresses used for resource operation ordering.'
        private = 'Provider-maintained internal data. Do not edit this field.'
        sensitive = 'Whether Terraform marks this output as sensitive. This does not encrypt the state file.'
        value = 'Stored value of a declared root output.'
        attribute = 'DynamoDB key attribute declarations, such as text order_id.'
        region = 'Region recorded for the emulated AWS resource.'
        range_key = 'Optional DynamoDB sort-key name. This lab declares only a partition key.'
        read_capacity = 'Recorded provisioned read capacity; this lab selects on-demand billing instead.'
        write_capacity = 'Recorded provisioned write capacity; this lab selects on-demand billing instead.'
        deletion_protection_enabled = 'Recorded table deletion-protection setting. This lab permits its reviewed cleanup.'
        table_class = 'Provider-recorded DynamoDB table class.'
        global_secondary_index = 'Optional DynamoDB global indexes; no such indexes are declared in this lesson.'
        local_secondary_index = 'Optional DynamoDB local indexes; no such indexes are declared in this lesson.'
        global_table_witness = 'Optional global-table witness configuration; outside this single-region lesson.'
        replica = 'Optional DynamoDB global-table replica settings; not requested by this module.'
        on_demand_throughput = 'Optional limits for on-demand DynamoDB throughput.'
        warm_throughput = 'Optional pre-warmed DynamoDB throughput settings.'
        point_in_time_recovery = 'Stored optional DynamoDB point-in-time recovery settings.'
        recovery_period_in_days = 'Provider-recorded recovery window, in days, for the enclosing optional table recovery setting.'
        ttl = 'Stored optional DynamoDB item-expiry settings. TTL means time to live.'
        stream_enabled = 'Whether a DynamoDB item-change stream is recorded as enabled.'
        stream_arn = 'Optional identity of a DynamoDB item-change stream.'
        stream_label = 'Optional provider-recorded DynamoDB stream label.'
        stream_view_type = 'Optional stream record contents: keys or item images.'
        server_side_encryption = 'Recorded DynamoDB encryption settings; do not infer real AWS durability from an emulator.'
        import_table = 'Optional DynamoDB data-import configuration; not requested by this module.'
        restore_backup_arn = 'Optional backup identity for a DynamoDB restoration.'
        restore_date_time = 'Optional time selected for restoring a DynamoDB table.'
        restore_source_name = 'Optional DynamoDB restoration source name.'
        restore_source_table_arn = 'Optional DynamoDB restoration source table identity.'
        restore_to_latest_time = 'Optional request to restore a DynamoDB table to the latest available point.'
        acceleration_status = 'Optional recorded S3 transfer-acceleration setting.'
        acl = 'Recorded S3 access-control-list setting; not a credential.'
        bucket_domain_name = 'Provider-recorded bucket domain. Use the explicit LocalStack endpoint for this lab.'
        bucket_namespace = 'Provider-recorded bucket namespace setting.'
        bucket_prefix = 'Optional provider input for generated bucket names; this lab uses an explicit bucket name.'
        bucket_region = 'Provider-recorded bucket region.'
        bucket_regional_domain_name = 'Provider-computed regional bucket domain; not the selected local API endpoint.'
        force_destroy = 'false refuses deletion of a nonempty bucket. Remove intended lab data before cleanup.'
        hosted_zone_id = 'Provider-computed S3 domain-zone identifier; this module does not create a DNS zone.'
        cors_rule = 'Optional cross-origin browser-access rules; not requested by this bucket resource.'
        grant = 'Recorded optional S3 access-control grants.'
        lifecycle_rule = 'Optional S3 object-expiry or storage-transition rules.'
        logging = 'Optional S3 access-log destination settings.'
        object_lock_enabled = 'Recorded object-retention lock setting.'
        object_lock_configuration = 'Optional S3 object-retention lock configuration.'
        replication_configuration = 'Optional S3 object replication settings.'
        request_payer = 'Recorded S3 requester-payment setting; this local exercise creates no real AWS bill.'
        server_side_encryption_configuration = 'Stored S3 encryption configuration returned by the provider.'
        versioning = 'Stored S3 object-versioning configuration.'
        website = 'Optional S3 website configuration; this module does not host its frontend in S3.'
        website_domain = 'Optional computed S3 website domain; not an application deployment.'
        website_endpoint = 'Optional computed S3 website address; not the configured local gateway.'
        url = 'Provider-recorded SQS queue URL used for queue operations.'
        name_prefix = 'Optional generated-name prefix; this module supplies an explicit queue name.'
        fifo_queue = 'false selects a standard SQS queue; it does not promise exactly-once delivery.'
        content_based_deduplication = 'Optional FIFO message-body deduplication setting; not enabled for this standard queue.'
        deduplication_scope = 'Optional FIFO deduplication scope; outside this standard queue lesson.'
        fifo_throughput_limit = 'Optional FIFO throughput setting; outside this standard queue lesson.'
        delay_seconds = 'Seconds a newly sent message waits before it can be received.'
        receive_wait_time_seconds = 'Default queue long-poll duration. The smoke check supplies its own five-second wait.'
        max_message_size = 'Maximum message-body size recorded by the provider, in bytes.'
        kms_data_key_reuse_period_seconds = 'Optional encryption data-key reuse duration, in seconds.'
        kms_master_key_id = 'Optional KMS encryption-key identifier. KMS means Key Management Service.'
        sqs_managed_sse_enabled = 'Recorded SQS-managed server-side encryption setting.'
        policy = 'Optional service access-policy JSON; no explicit policy is declared in this module.'
        redrive_policy = 'Optional dead-letter-queue policy; no dead-letter queue is created in this slice.'
        redrive_allow_policy = 'Optional policy controlling dead-letter-queue sources.'
        timeouts = 'Optional operation wait durations understood by the provider.'
        enabled = 'Boolean enabling the setting in this enclosing optional feature block.'
        attribute_name = 'Attribute selected by an enclosing optional feature block, such as item expiry.'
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
