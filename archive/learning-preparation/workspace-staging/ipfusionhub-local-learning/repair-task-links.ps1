$ErrorActionPreference = 'Stop'
$learningRoot = 'C:\Users\CharanSaiM\OneDrive - KnackForge Soft Solutions Pvt Ltd\Documents\knackforge docs\SOW2\project 1- IPFusionHub\2) Hands-on_learning'
$traceRoot = Join-Path $learningRoot 'tracebility-doc'
$newIndex = Join-Path $traceRoot '0) task.md'
$task1Name = 'TASK-001-SOURCE-REVIEW-AND-MINIKUBE-LEARNING-PLAN.md'
$readmePath = Join-Path $learningRoot 'README.md'
$progressivePath = Join-Path $learningRoot 'Knowledge_base/Progressive.md'
$task2Path = Join-Path $traceRoot 'TASK-002-CREATE-PRIVATE-LEARNING-REPOSITORY.md'
$task3Path = Join-Path $traceRoot 'TASK-003-STAGE0-WORKSTATION-AND-CLUSTER.md'

foreach ($path in @($readmePath, $newIndex, $task2Path, $task3Path, $progressivePath)) {
    $body = [IO.File]::ReadAllText($path)
    $body = $body.Replace('(tracebility-doc/tasks.md)', '(<tracebility-doc/0) task.md>)').Replace('(tasks.md)', '(<0) task.md>)')
    if ($path -eq $readmePath) {
        $body = $body.Replace('(docs/charan-doc/' + $task1Name + ')', '(tracebility-doc/' + $task1Name + ')')
    }
    if ($path -eq $progressivePath) {
        $body = $body.Replace('(../docs/charan-doc/' + $task1Name + ')', '(../tracebility-doc/' + $task1Name + ')')
    }
    if ($path -in @($newIndex, $task2Path, $task3Path)) {
        $body = $body.Replace('(../docs/charan-doc/' + $task1Name + ')', '(' + $task1Name + ')')
    }
    if ($path -eq $task2Path) {
        $body = $body.Replace('This record continues numbering without relocating the original audit.', 'This record continues the original numbering. The user subsequently moved Task 001 into tracebility-doc and removed its old folder; navigation links now use that location.')
        if (-not $body.Contains('renamed the index to `0) task.md`')) {
            $followup = 'Follow-up (2026-10-11): renamed the index to `0) task.md` at the user''s request so it sorts before numbered records. Updated README, task and historical-log navigation links; repaired Task 001 relative links after the user''s move. The first link-update command stopped on a PowerShell syntax error after copying the prepared records and renaming the index. This follow-up completed the remaining link repairs.'
            $body = $body.Replace('### Handover', $followup + [Environment]::NewLine + [Environment]::NewLine + '### Handover')
        }
    }
    [IO.File]::WriteAllText($path, $body, [Text.UTF8Encoding]::new($false))
}

$task1Path = Join-Path $traceRoot $task1Name
$task1 = [IO.File]::ReadAllText($task1Path).Replace('](../../', '](../')
$task1 = $task1.Replace('Next task: Not assigned.', 'Follow-up (2026-10-11): the user authorized Stage 0, requested private repository creation first, and moved this record into tracebility-doc. Earlier observations above remain historical; Task 002 records the repository outcome.' + [Environment]::NewLine + [Environment]::NewLine + 'Next task: 002 - Create private learning repository.')
[IO.File]::WriteAllText($task1Path, $task1, [Text.UTF8Encoding]::new($false))

# Validate repository navigation links in changed task files, including spaces
# and parentheses in the renamed index's angle-bracket Markdown target.
foreach ($path in @($readmePath, $newIndex, $task1Path, $task2Path, $task3Path)) {
    $body = [IO.File]::ReadAllText($path)
    foreach ($match in [regex]::Matches($body, '\]\((?:<([^>]+)>|([^\s\)]+))\)')) {
        $link = $match.Groups[1].Value
        if (-not $link) { $link = $match.Groups[2].Value }
        if ($link -match '^https?://') { continue }
        if (-not (Test-Path -LiteralPath (Join-Path (Split-Path $path) $link))) {
            throw "Missing local link: $link"
        }
    }
}

git -C "$learningRoot" diff --check
if ($LASTEXITCODE -ne 0) { throw 'Whitespace check failed' }
Get-ChildItem -LiteralPath $traceRoot -File | Sort-Object Name | Select-Object Name
git -C "$learningRoot" status --short
