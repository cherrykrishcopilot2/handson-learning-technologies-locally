# Prepare the requested document and reference changes in the writable staging directory.
# This script reads the learning repository. It does not change the repository or cluster.
$ErrorActionPreference = 'Stop'
$repoPath = 'C:\Users\CharanSaiM\OneDrive - KnackForge Soft Solutions Pvt Ltd\Documents\knackforge docs\SOW2\project 1- IPFusionHub\2) Hands-on_learning'
$draftPath = Join-Path $PSScriptRoot 'files'
New-Item -ItemType Directory -Path $draftPath -Force | Out-Null
$textEncoding = [Text.UTF8Encoding]::new($false)
$fence = ([string][char]96) * 3

# Change project identifiers. Keep ordinary words, such as confusion, intact.
function Convert-ProjectNames([string]$text) {
    $text = $text.Replace('FUSIONLAB-APPLICATION-LEARNING-PROPOSAL.md', 'ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md')
    $text = [regex]::Replace($text, '(?i)fusionlab-local-platform', 'order-processing-local-platform')
    # Replace example corporate hostnames with an explicitly illustrative hostname.
    $text = [regex]::Replace($text, '(?i)dev\.ipsfusionhub\.honeywell\.com', 'orders.example.test')
    $text = [regex]::Replace($text, '(?i)dev\.ipsfusionhub\.\.\.', 'orders.example.test')
    $text = [regex]::Replace($text, '(?i)tls-dev-ipsfusionhub-honeywell-com', 'tls-orders-example-test')
    $text = [regex]::Replace($text, '(?i)ips[-_ ]+fusion(?:hub)?', 'order-portal')
    $text = [regex]::Replace($text, '(?i)ips?fusionhub', 'order-portal')
    $text = [regex]::Replace($text, '(?i)fusionhub', 'order-portal')
    $text = [regex]::Replace($text, '(?i)fusionlab', 'order-processing-lab')
    $text = [regex]::Replace($text, '(?i)(?<![a-z])fusion(?![a-z])', 'order-portal')
    return $text
}

# Save a draft and create its parent directory when needed.
function Save-Draft([string]$relativePath, [string]$text) {
    $targetPath = Join-Path $draftPath $relativePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $targetPath) -Force | Out-Null
    [IO.File]::WriteAllText($targetPath, $text, $textEncoding)
}

# Read the authored documents and imported text references.
$sourceFiles = @()
foreach ($folderName in @('Goal', 'Knowledge_base', 'tracebility-doc', 'labs\stage-01-terraform')) {
    $sourceFiles += Get-ChildItem -LiteralPath (Join-Path $repoPath $folderName) -File |
        Where-Object { $_.Extension -in @('.md', '.txt') }
}
foreach ($fileName in @('README.md', 'AGENTS.md', 'LEARNING_CODE_STANDARD.md')) {
    $sourceFiles += Get-Item -LiteralPath (Join-Path $repoPath $fileName)
}
foreach ($sourceFile in $sourceFiles) {
    $relativePath = $sourceFile.FullName.Substring($repoPath.Length + 1)
    $sourceText = [IO.File]::ReadAllText($sourceFile.FullName)
    # Use repository-relative descriptions instead of inventing a renamed parent directory.
    if ($relativePath -eq 'tracebility-doc\TASK-001-SOURCE-REVIEW-AND-MINIKUBE-LEARNING-PLAN.md') {
        $sourceText = [regex]::Replace($sourceText, '(?m)^Workspace:.*$', 'Workspace: this learning repository root; its parent directory is outside this repository.')
    }
    if ($relativePath -eq 'tracebility-doc\TASK-002-CREATE-PRIVATE-LEARNING-REPOSITORY.md') {
        $sourceText = [regex]::Replace($sourceText, '(?m)^Local project:.*$', 'Local project: this learning repository root.')
    }
    $updatedText = Convert-ProjectNames $sourceText
    $relativePath = Convert-ProjectNames $relativePath
    if ($updatedText -cne [IO.File]::ReadAllText($sourceFile.FullName)) {
        Save-Draft $relativePath $updatedText
    }
}

# Load a prepared document, or read its unchanged source.
function Read-Document([string]$relativePath) {
    $preparedPath = Join-Path $draftPath $relativePath
    if (Test-Path -LiteralPath $preparedPath) { return [IO.File]::ReadAllText($preparedPath) }
    return [IO.File]::ReadAllText((Join-Path $repoPath $relativePath))
}

# Add an architecture chart that separates requests from resource management.
$proposalName = 'Goal\ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md'
$proposal = Read-Document $proposalName
$proposal = $proposal.Replace('# order-processing-lab: learn through one order-processing application', '# Order Processing Lab: learn through one application')
$architecture = @'
## Target architecture

This chart shows the proposed system after the later milestones are complete.
It does not show the current deployed state.
LocalStack starts as a Docker container outside Minikube.
The current shell is PowerShell. Docker Desktop uses its WSL2 backend.

@@mermaid
flowchart TB
  %% Git supplies the declared application configuration.
  GIT["Git repository: application manifests"]
  USER["Browser: submit an order and read its status"]

  subgraph HOST["Local Windows computer: PowerShell and Docker Desktop"]
    direction TB
    TG["Terragrunt: module inputs and dependencies"]
    TF["Terraform: create local AWS resources"]
    TG --> TF

    subgraph CLUSTER["Existing Minikube cluster: later target"]
      direction TB
      ARGO["Argo CD: reconcile application manifests"]
      MESH["Istio: ingress and traffic policy"]
      FRONT["Frontend Pod: serve the web interface"]
      API["API Pod: validate and accept orders"]
      WORKER["Worker Pod: process queued orders"]
      MESH -->|"web requests"| FRONT
      MESH -->|"API requests"| API
      %% Deployment arrows are separate from application requests.
      ARGO -.-> FRONT
      ARGO -.-> API
      ARGO -.-> WORKER
    end

    subgraph EMULATOR["LocalStack Docker container: emulated AWS services"]
      direction LR
      DB["DynamoDB: order records"]
      QUEUE["SQS: processing messages"]
      FILES["S3: receipt files"]
    end

    API -->|"store and read orders"| DB
    API -->|"enqueue order ID"| QUEUE
    WORKER -->|"receive and acknowledge messages"| QUEUE
    WORKER -->|"update order status"| DB
    WORKER -->|"save receipt"| FILES
    %% Terraform creates the infrastructure used by the application.
    TF -.-> DB
    TF -.-> QUEUE
    TF -.-> FILES
  end

  GIT -.-> ARGO
  USER -->|"HTTP requests"| MESH
  classDef app fill:#dcfce7,stroke:#16a34a,color:#14532d;
  classDef platform fill:#ede9fe,stroke:#7c3aed,color:#3b0764;
  classDef aws fill:#fef3c7,stroke:#d97706,color:#78350f;
  class FRONT,API,WORKER app;
  class ARGO,MESH,TG,TF platform;
  class DB,QUEUE,FILES aws;
@@end

Solid arrows show application requests or tool input.
Dotted arrows show resource management or Git reconciliation.
The browser runs the frontend code and sends API requests through the ingress.
Argo CD controls deployment. Istio controls application traffic.
Terraform creates the table, queue, and bucket. The API and worker write their contents.
Image building and loading are separate Docker steps covered in the application milestones.
The first Docker and Kubernetes lessons use direct ports or port-forwarding before Istio is installed.

'@
$architecture = $architecture.Replace('@@mermaid', $fence + 'mermaid').Replace('@@end', $fence)
$proposal = $proposal.Replace('## Application scope', $architecture + [Environment]::NewLine + '## Application scope')
Save-Draft $proposalName $proposal

# Add two teaching charts beside the existing explanations.
$teacherName = 'labs\stage-01-terraform\Terraform Teacher.md'
$teacher = Read-Document $teacherName
$driftChart = @'
### See how Terraform finds drift

Drift means that the live object differs from the declared configuration.
The arrows show the inputs to a normal plan and the proposed repair.
An apply is a separate action after you review the plan.

@@mermaid
flowchart LR
  %% A manual change affects the live label first.
  MANUAL["kubectl changes the live label"] --> LIVE["Kubernetes: changed label"]
  CONFIG["Configuration: exercise is baseline"] --> PLAN["Normal Terraform plan"]
  STATE["Stored state: managed namespace mapping"] --> PLAN
  LIVE -->|"provider reads the live object"| PLAN
  PLAN --> REVIEW["Review the saved repair plan"]
  REVIEW --> APPLY["Apply: restore the baseline label"]
  APPLY --> FIXED["Kubernetes: baseline label restored"]
  APPLY --> UPDATED["State: record the apply result"]
@@end

The manual change does not edit the HCL files.
The next normal plan reads the live object through the provider.
The plan proposes a change. Apply performs that change.
This diagram assumes the normal refresh behavior used by this lesson.

'@
$driftChart = $driftChart.Replace('@@mermaid', $fence + 'mermaid').Replace('@@end', $fence)
$teacher = $teacher.Replace('## 5. Take a tour of every file', $driftChart + [Environment]::NewLine + '## 5. Take a tour of every file')
$practiceChart = @'
### Read the practice route

Follow this route one operation at a time.
Each plan is a proposal. Read it before you apply it.

@@mermaid
flowchart TD
  %% Preparation checks the directory before resource changes.
  PREP["A: init, format check, and validate"] --> CREATE["B: save and review creation plan"]
  CREATE --> APPLY["C: apply creation plan"]
  APPLY --> VERIFY["Inspect the live namespace and stored state"]
  VERIFY --> MATCH["D: plan shows no changes"]
  MATCH --> DRIFT["E: change one live label with kubectl"]
  DRIFT --> REPAIR["Save and review the repair plan"]
  REPAIR --> RESTORE["F: apply the repair and verify the label"]
  RESTORE --> CLEAN["Plan shows no changes again"]
  CLEAN --> REMOVE["G: save and review the destroy plan"]
  REMOVE --> DESTROY["Apply the destroy plan"]
  DESTROY --> CHECK["Verify namespace absent and managed state empty"]
@@end

The repair changes a label in place.
The destroy step removes only the empty practice namespace.
Refresh readable copies after a saved plan or state change, as described in Section 8.
The chart explains the exercise. It does not run these operations.

'@
$practiceChart = $practiceChart.Replace('@@mermaid', $fence + 'mermaid').Replace('@@end', $fence)
$teacher = $teacher.Replace('### Step A: Prepare the directory', $practiceChart + [Environment]::NewLine + '### Step A: Prepare the directory')
Save-Draft $teacherName $teacher

# Keep the diagram convention with the repository's teaching instructions.
$instructions = Read-Document 'AGENTS.md'
$instructions = $instructions.Replace('Update the lesson when related code or learning decisions change.', @'
Update the lesson when related code or learning decisions change.
Add Mermaid flowcharts when they help explain architecture, dependencies, lifecycle, or failure recovery.
Use clear labels and short explanations based on ASD-STE100 beside each chart.
Explain arrow meanings and distinguish target architecture from observed deployment.
Use Order Processing Lab as the project name and order-processing-lab for example lab identifiers.
'@)
Save-Draft 'AGENTS.md' $instructions
$standard = Read-Document 'LEARNING_CODE_STANDARD.md'
$standard = $standard.Replace('Preserve supplied reference materials as historical sources.', 'Preserve reference context and historical execution evidence. Clearly label any user-requested naming adaptation.')
$standard = $standard.Replace('## Prepare readable copies', @'
## Teach with diagrams

Add a Mermaid flowchart when it makes a teaching concept easier to follow.
Use diagrams for request paths, resource management, command order, or failure recovery.
Use short labels. Define new terms in the text beside the diagram.
Explain the arrows and the boundaries between tools.
Mark proposed systems as targets. Do not present a diagram as proof of deployment.
Keep the explanations based on ASD-STE100. A diagram supports the explanation.
Update diagrams when the related code or architecture changes.

## Prepare readable copies
'@)
Save-Draft 'LEARNING_CODE_STANDARD.md' $standard

# Explain that imported names and example hosts are now adapted for this learning repository.
$referenceNotice = @'

## Reference naming adaptation

Updated on 2026-10-11 at the user's request.
Project identifiers in these notes and the starter archive use generic learning names.
Example application hostnames use orders.example.test and are illustrative.
These copies are adapted references, not exact originals or proof of a deployed environment.
The starter archive still demonstrates Kind. The active course uses the existing Minikube profile.

'@
Save-Draft 'Knowledge_base\README.md' ((Read-Document 'Knowledge_base\README.md') + $referenceNotice)

# Rebuild the small text-only starter archive with matching names and references.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$oldArchivePath = Join-Path $repoPath 'Knowledge_base\fusionlab-local-platform.zip'
$newArchivePath = Join-Path $draftPath 'Knowledge_base\order-processing-local-platform.zip'
New-Item -ItemType Directory -Path (Split-Path -Parent $newArchivePath) -Force | Out-Null
if (Test-Path -LiteralPath $newArchivePath) { throw 'Prepared archive already exists; inspect it before rebuilding.' }
$oldArchive = [IO.Compression.ZipFile]::OpenRead($oldArchivePath)
$newArchive = [IO.Compression.ZipFile]::Open($newArchivePath, [IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($entry in $oldArchive.Entries) {
        $entryName = Convert-ProjectNames $entry.FullName
        $reader = [IO.StreamReader]::new($entry.Open(), [Text.Encoding]::UTF8, $true)
        try { $entryText = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $entryText = Convert-ProjectNames $entryText
        if ($entryName -eq 'order-processing-local-platform/README.md') {
            $entryText += $referenceNotice
        }
        $newEntry = $newArchive.CreateEntry($entryName, [IO.Compression.CompressionLevel]::Optimal)
        $newEntry.LastWriteTime = $entry.LastWriteTime
        $writer = [IO.StreamWriter]::new($newEntry.Open(), $textEncoding)
        try { $writer.Write($entryText) } finally { $writer.Dispose() }
    }
} finally {
    $newArchive.Dispose()
    $oldArchive.Dispose()
}

# Update the current task chain and record what is planned and what changed.
$previousTask = Read-Document 'tracebility-doc\TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md'
$previousTask = $previousTask.Replace('Next task: Not assigned.', @'
### Follow-up: 2026-10-11 - Diagrams and generic project names

The proposal was committed and pushed as de40631b824f532b88295a39dadb821f3b695b7d.
The user requested a generic project name and Mermaid flowcharts in the proposal and teaching files.
Task 011 records those changes. The application plan remains a proposal.

Next task: 011 - Add learning diagrams and generic project names.
'@)
Save-Draft 'tracebility-doc\TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md' $previousTask
$taskIndex = Read-Document 'tracebility-doc\0) task.md'
$taskIndex = $taskIndex.TrimEnd() + [Environment]::NewLine + '| 011 | Learning diagrams and generic project names | Documentation and reference adaptation complete; learner checkpoints unchanged | 2026-10-11 | [Task 011](TASK-011-LEARNING-DIAGRAMS-AND-PROJECT-NAMES.md) |' + [Environment]::NewLine
Save-Draft 'tracebility-doc\0) task.md' $taskIndex
$taskRecord = @'
# TASK: 011 - Add learning diagrams and generic project names

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.
The user requested a Mermaid architecture chart in the application learning proposal.
They requested removal of the former project branding throughout the repository.
They also requested Mermaid flowcharts in Teacher.md files whenever a chart helps them understand.
Continue using explanations based on ASD-STE100 Simplified Technical English.
Previous task: [Task 010](TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md).

## Implementation

Repository: handson-learning-technologies-locally, branch main.
Starting revision: de40631b824f532b88295a39dadb821f3b695b7d.
Selected name: Order Processing Lab. Example identifiers use order-processing-lab.
Renamed the [proposal](../Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md).
Added a target architecture chart that separates application traffic from GitOps and infrastructure management.
Added drift and lifecycle flowcharts in [Terraform Teacher.md](<../labs/stage-01-terraform/Terraform Teacher.md>).
Recorded the diagram convention in AGENTS.md and LEARNING_CODE_STANDARD.md.
Updated matching names and links in the current documents and imported reference notes.
Renamed and rebuilt the starter archive as order-processing-local-platform.zip.
Adapted all 41 text entries and their paths consistently.
Marked the references as adapted copies. Illustrative hostnames use orders.example.test.
Replaced local absolute workspace descriptions with repository-relative wording where the parent directory retains its original name.
The parent directory is outside this repository and was not renamed.
Existing Terraform HCL, live resources, and generated plans/state were not changed.
Historical Git commits were not rewritten.

## Execution

Observed: read project instructions, task records, the proposal, the teaching lesson, and name matches in tracked sources.
Read the starter archive entry list before adapting it.
An initial broad search returned excessive output; a repository-relative search identified the affected files.
Reviewed diagram boundaries and labelled arrows against the documented architecture and exercise.
Validation and publication evidence will be added after the prepared files are checked.
No lab resource operation is required for this documentation change.

## Results

Status: prepared for verification and publication.
The application proposal remains pending agreement. Learner checkpoints remain open.
The starter remains a reference for Kind; this task does not migrate or deploy that starter.

### Handover

- Starting point: renamed application proposal and Terraform Teacher.md.
- Remaining work: continue the current lesson and decide whether to adopt the proposed application course.
- Acceptance: charts explain the target system and practice steps; current project names and links are consistent.
- Authorization/dependencies: the user authorized naming and diagram changes. Standing commit/push permission applies.

Next task: Not assigned.
'@
Save-Draft 'tracebility-doc\TASK-011-LEARNING-DIAGRAMS-AND-PROJECT-NAMES.md' $taskRecord

# Report the prepared paths without printing reference contents.
Get-ChildItem -LiteralPath $draftPath -Recurse -File | ForEach-Object { $_.FullName.Substring($draftPath.Length + 1) }
