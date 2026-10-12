$ErrorActionPreference = 'Stop'
$learningRoot = 'C:\Users\CharanSaiM\OneDrive - KnackForge Soft Solutions Pvt Ltd\Documents\knackforge docs\SOW2\project 1- IPFusionHub\2) Hands-on_learning'
$labPath = Join-Path $learningRoot 'labs\stage-01-terraform'
$terraformExe = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'
function Invoke-LabTerraform {
    param([string[]]$Arguments)
    & $terraformExe ('-chdir=' + $labPath) @Arguments
    if ($LASTEXITCODE -ne 0) { throw ('Terraform failed: ' + ($Arguments -join ' ')) }
}
function Assert-LabPlan {
    param([string]$PlanFile, [string]$ExpectedAction)
    $planJson = & $terraformExe ('-chdir=' + $labPath) show -json $PlanFile
    if ($LASTEXITCODE -ne 0) { throw 'Could not read plan.' }
    $plan = ($planJson -join "`n") | ConvertFrom-Json
    $changes = @($plan.resource_changes | Where-Object { ($_.change.actions -join ',') -ne 'no-op' })
    if ($changes.Count -ne 1 -or $changes[0].address -ne 'kubernetes_namespace_v1.lab' -or ($changes[0].change.actions -join ',') -ne $ExpectedAction) { throw 'Plan contains unexpected resource changes.' }
    $namespaceMetadata = $changes[0].change.after.metadata
    if ($ExpectedAction -eq 'delete') { $namespaceMetadata = $changes[0].change.before.metadata }
    if ($namespaceMetadata[0].name -ne 'platform-iac-lab') { throw 'Plan targets an unexpected namespace.' }
    Write-Output ('Verified plan: ' + $ExpectedAction + ' only kubernetes_namespace_v1.lab/platform-iac-lab')
}
function Assert-NoDrift {
    & $terraformExe ('-chdir=' + $labPath) plan -detailed-exitcode -input=false -no-color
    if ($LASTEXITCODE -ne 0) { throw 'Expected a no-change plan.' }
}
$endpoint = kubectl --context=minikube config view --minify -o 'jsonpath={.clusters[0].cluster.server}'
if ($LASTEXITCODE -ne 0 -or ([uri]$endpoint).Host -notin @('127.0.0.1','localhost','::1')) { throw 'Expected the existing local Minikube endpoint.' }
$before = @(kubectl --context=minikube get namespaces -o 'jsonpath={.items[*].metadata.name}')
if ($LASTEXITCODE -ne 0) { throw 'Could not inventory namespaces.' }
$existing = kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name
if ($LASTEXITCODE -ne 0 -or $existing) { throw 'Expected an unused sandbox namespace.' }
Assert-LabPlan -PlanFile 'create.tfplan' -ExpectedAction 'create'
Invoke-LabTerraform -Arguments @('apply','-input=false','-no-color','create.tfplan')
Invoke-LabTerraform -Arguments @('output','-no-color')
Invoke-LabTerraform -Arguments @('state','list')
$createdJson = kubectl --context=minikube get namespace platform-iac-lab -o json
if ($LASTEXITCODE -ne 0) { throw 'Could not inspect the created namespace.' }
$created = ($createdJson -join "`n") | ConvertFrom-Json
if ($created.metadata.labels.exercise -ne 'baseline') { throw 'Unexpected initial label.' }
Write-Output ('Created namespace UID: ' + $created.metadata.uid)
Assert-NoDrift
kubectl --context=minikube label namespace platform-iac-lab exercise=changed-outside-terraform --overwrite
if ($LASTEXITCODE -ne 0) { throw 'Drift injection failed.' }
Invoke-LabTerraform -Arguments @('plan','-input=false','-no-color','-out=repair.tfplan')
Assert-LabPlan -PlanFile 'repair.tfplan' -ExpectedAction 'update'
Invoke-LabTerraform -Arguments @('apply','-input=false','-no-color','repair.tfplan')
$repairedJson = kubectl --context=minikube get namespace platform-iac-lab -o json
if ($LASTEXITCODE -ne 0) { throw 'Could not inspect repair.' }
$repaired = ($repairedJson -join "`n") | ConvertFrom-Json
if ($repaired.metadata.labels.exercise -ne 'baseline' -or $repaired.metadata.uid -ne $created.metadata.uid) { throw 'Expected label restoration without namespace replacement.' }
Assert-NoDrift
$workloadsJson = kubectl --context=minikube -n platform-iac-lab get pods -o json
if ($LASTEXITCODE -ne 0 -or ((($workloadsJson -join "`n") | ConvertFrom-Json).items.Count -ne 0)) { throw 'Sandbox contains unexpected Pods.' }
Invoke-LabTerraform -Arguments @('plan','-destroy','-input=false','-no-color','-out=destroy.tfplan')
Assert-LabPlan -PlanFile 'destroy.tfplan' -ExpectedAction 'delete'
Invoke-LabTerraform -Arguments @('apply','-input=false','-no-color','destroy.tfplan')
$remaining = kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name
if ($LASTEXITCODE -ne 0 -or $remaining) { throw 'Namespace was not removed.' }
$stateAddresses = & $terraformExe ('-chdir=' + $labPath) state list
if ($LASTEXITCODE -ne 0 -or $stateAddresses) { throw 'Expected empty managed state.' }
$after = @(kubectl --context=minikube get namespaces -o 'jsonpath={.items[*].metadata.name}')
if ($LASTEXITCODE -ne 0 -or (Compare-Object $before $after)) { throw 'Other namespace names changed; inspect.' }
Write-Output ('Preserved namespace names: ' + ($after -join ' '))
Write-Output 'PASS: create, no-change plan, label drift, in-place repair, no-change plan, destroy, namespace absence, empty managed state.'
