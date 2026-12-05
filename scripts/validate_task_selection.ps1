[CmdletBinding()]
param(
    [switch]$PrintGeneratedBlock,
    [switch]$WriteLedger,
    [switch]$HistoricalAsOf
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch {}

$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$manifestPath = Join-Path $root 'metadata\task-selection.json'
$errors = New-Object System.Collections.ArrayList

function Test-JsonInteger($Value) {
    if ($null -eq $Value) { return $false }
    $isIntegerType = $Value -is [sbyte] -or $Value -is [byte] -or
        $Value -is [int16] -or $Value -is [uint16] -or
        $Value -is [int32] -or $Value -is [uint32] -or
        $Value -is [int64] -or $Value -is [uint64]
    if (-not $isIntegerType) { return $false }
    if ($Value -is [uint64]) { return $Value -le [uint64][int]::MaxValue }
    $number = [int64]$Value
    return $number -ge [int]::MinValue -and $number -le [int]::MaxValue
}
$strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)

function Add-Error([string]$Message) { [void]$errors.Add($Message) }
function Stop-IfErrors {
    if ($errors.Count -gt 0) {
        foreach ($message in $errors) { Write-Host ('[ERROR] {0}' -f $message) }
        Write-Host ('作業選択検証に失敗しました: error={0}' -f $errors.Count)
        exit 1
    }
}
function Read-StrictUtf8Text([string]$Path, [string]$DisplayPath) {
    try { return [System.IO.File]::ReadAllText($Path, $strictUtf8) }
    catch { Add-Error ('{0}を厳格なUTF-8として読み込めません: {1}' -f $DisplayPath, $_.Exception.Message); return $null }
}
function Has-Property($Object, [string]$Name) {
    return $null -ne $Object -and @($Object.PSObject.Properties.Name) -ccontains $Name
}
function Test-Shape($Object, [string]$Context, [string[]]$Required, [string[]]$Optional = @()) {
    if ($null -eq $Object -or -not ($Object -is [System.Management.Automation.PSCustomObject])) {
        Add-Error ('{0}はJSONオブジェクトでなければなりません。' -f $Context); return $false
    }
    $valid = $true
    $names = @($Object.PSObject.Properties.Name)
    foreach ($name in $Required) {
        if (-not ($names -ccontains $name)) { Add-Error ('{0}に必須キーがありません: {1}' -f $Context, $name); $valid = $false }
    }
    foreach ($name in $names) {
        if (-not (@($Required + $Optional) -ccontains $name)) { Add-Error ('{0}に未知のキーがあります: {1}' -f $Context, $name); $valid = $false }
    }
    return $valid
}
function Test-DuplicateJsonKeys([string]$Text, [string]$DisplayPath) {
    $frames = New-Object System.Collections.ArrayList
    for ($index = 0; $index -lt $Text.Length; $index++) {
        $character = $Text[$index]
        if ($character -eq '"') {
            $start = $index; $index++
            while ($index -lt $Text.Length) {
                if ($Text[$index] -eq '\') { $index += 2; continue }
                if ($Text[$index] -eq '"') { break }
                $index++
            }
            if ($index -ge $Text.Length) { return }
            $lookAhead = $index + 1
            while ($lookAhead -lt $Text.Length -and [char]::IsWhiteSpace($Text[$lookAhead])) { $lookAhead++ }
            if ($lookAhead -lt $Text.Length -and $Text[$lookAhead] -eq ':' -and $frames.Count -gt 0) {
                $frame = $frames[$frames.Count - 1]
                if ($frame.Type -eq 'object') {
                    try {
                        $name = [string]($Text.Substring($start, $index - $start + 1) | ConvertFrom-Json)
                        if (-not $frame.Keys.Add($name)) { Add-Error ('{0}に重複JSONキーがあります: {1}' -f $DisplayPath, $name) }
                    } catch {}
                }
            }
            continue
        }
        if ($character -eq '{') {
            $keys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
            [void]$frames.Add([pscustomobject]@{ Type = 'object'; Keys = $keys }); continue
        }
        if ($character -eq '[') { [void]$frames.Add([pscustomobject]@{ Type = 'array'; Keys = $null }); continue }
        if (($character -eq '}' -or $character -eq ']') -and $frames.Count -gt 0) { $frames.RemoveAt($frames.Count - 1) }
    }
}
function ConvertFrom-StrictJson([string]$Text, [string]$DisplayPath) {
    Test-DuplicateJsonKeys $Text $DisplayPath
    try { return ($Text | ConvertFrom-Json) }
    catch { Add-Error ('{0}をJSONとして解析できません: {1}' -f $DisplayPath, $_.Exception.Message); return $null }
}
function Get-DateValue($Value, [string]$Context, [bool]$Nullable) {
    if ($null -eq $Value) {
        if (-not $Nullable) { Add-Error ('{0}はYYYY-MM-DDでなければなりません。' -f $Context) }
        return $null
    }
    if (-not ($Value -is [string]) -or [string]$Value -cnotmatch '^\d{4}-\d{2}-\d{2}$') {
        Add-Error ('{0}はYYYY-MM-DDでなければなりません: {1}' -f $Context, $Value); return $null
    }
    $parsed = [datetime]::MinValue
    if (-not [datetime]::TryParseExact([string]$Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$parsed)) {
        Add-Error ('{0}は実在する日付でなければなりません: {1}' -f $Context, $Value); return $null
    }
    return $parsed.Date
}
function Get-Lane($Task, [int]$EmergencyPriority, [string]$ResearchPattern) {
    if ([int]$Task.Priority -eq $EmergencyPriority) { return 'emergency' }
    if ([string]$Task.Id -match $ResearchPattern) { return 'research' }
    return 'ordinary'
}
function Test-TaskComplete($Task, [datetime]$AsOf) {
    if (-not [bool]$Task.Checked -or [string]$Task.State -cne 'done' -or -not [bool]$Task.CompletionRecord) { return $false }
    if ($null -eq $Task.CompletionDate) { return $true }
    return ([datetime]$Task.CompletionDate).Date -le $AsOf.Date
}
function Sort-LaneTasks($Tasks) {
    return @($Tasks | Sort-Object `
        @{ Expression = { if ([string]$_.State -ceq 'in-progress') { 0 } else { 1 } } }, `
        @{ Expression = { [int]$_.Priority } }, `
        @{ Expression = { [int]$_.Rank } }, `
        @{ Expression = { [string]$_.Id } })
}
function Sort-LegacyTasks($Tasks) {
    return @($Tasks | Sort-Object `
        @{ Expression = { if ([string]$_.State -ceq 'in-progress') { 0 } else { 1 } } }, `
        @{ Expression = { [int]$_.Priority } }, `
        @{ Expression = { [int]$_.Rank } }, `
        @{ Expression = { [string]$_.Id } })
}
function Get-OrdinaryCounter([int]$Initial, $Events, [int]$Slots) {
    $counter = [Math]::Min($Slots, [Math]::Max(0, $Initial))
    foreach ($event in @($Events | Sort-Object @{ Expression = { [int]$_.Sequence } })) {
        if ([string]$event.Lane -ceq 'ordinary') { $counter = [Math]::Min($Slots, $counter + 1) }
        elseif ([string]$event.Lane -ceq 'research' -and [string]$event.Outcome -ceq 'completed') { $counter = 0 }
    }
    return $counter
}
function Select-Task {
    param(
        [object[]]$Tasks, [datetime]$AsOf, [int]$ResearchTargetCount, [int]$OrdinaryCounter,
        [Nullable[datetime]]$ZeroTargetAuditedOn, [object[]]$Events, [object[]]$ResearchRechecks,
        [bool]$ActivationComplete, $Policy
    )
    $complete = @{}
    foreach ($task in $Tasks) { $complete[[string]$task.Id] = Test-TaskComplete $task $AsOf }
    $candidates = New-Object System.Collections.ArrayList
    foreach ($task in $Tasks) {
        if ([bool]$task.Checked -or -not (@($Policy.candidateStates) -ccontains [string]$task.State)) { continue }
        $dependenciesComplete = $true
        foreach ($dependency in @($task.Dependencies)) {
            if (-not $complete.ContainsKey([string]$dependency) -or -not [bool]$complete[[string]$dependency]) { $dependenciesComplete = $false; break }
        }
        if ($dependenciesComplete) { [void]$candidates.Add($task) }
    }
    $orderedAll = @((Sort-LegacyTasks @($candidates)))
    $candidateIds = @($orderedAll | ForEach-Object { [string]$_.Id })
    $selected = $null; $lane = 'none'; $reason = 'blocked-audit'; $debtRetained = $false
    $reasonCodes = New-Object System.Collections.ArrayList
    $dueCardIds = New-Object System.Collections.ArrayList
    $zeroTargetAuditDue = $false
    $researchDebt = $OrdinaryCounter -ge [int]$Policy.ordinarySlots
    if ($researchDebt) { [void]$reasonCodes.Add('ordinary-slots-due') }
    if ($ResearchTargetCount -eq 0) {
        if ($null -eq $ZeroTargetAuditedOn -or $ZeroTargetAuditedOn.AddDays([int]$Policy.zeroTargetAuditDays) -le $AsOf) {
            $researchDebt = $true; $zeroTargetAuditDue = $true; [void]$reasonCodes.Add('zero-target-audit-due')
        }
    }
    $dueRechecks = New-Object System.Collections.ArrayList
    foreach ($recheck in @($ResearchRechecks)) {
        if ([datetime]$recheck.DueOn -le $AsOf) {
            $researchDebt = $true
            [void]$dueCardIds.Add([string]$recheck.CardId)
            [void]$dueRechecks.Add($recheck)
        }
    }
    $dueRechecks = @($dueRechecks | Sort-Object @{ Expression = { [datetime]$_.DueOn } }, @{ Expression = { [string]$_.CardId } })
    $dueCardIds = @($dueRechecks | ForEach-Object { [string]$_.CardId } | Select-Object -Unique)
    if ($dueCardIds.Count -gt 0) { [void]$reasonCodes.Add('research-card-due') }
    $emergency = @((Sort-LaneTasks @($candidates | Where-Object { (Get-Lane $_ ([int]$Policy.emergencyPriority) ([string]$Policy.researchIdPattern)) -ceq 'emergency' })))
    $ordinary = @((Sort-LaneTasks @($candidates | Where-Object { (Get-Lane $_ ([int]$Policy.emergencyPriority) ([string]$Policy.researchIdPattern)) -ceq 'ordinary' })))
    $research = @((Sort-LaneTasks @($candidates | Where-Object { (Get-Lane $_ ([int]$Policy.emergencyPriority) ([string]$Policy.researchIdPattern)) -ceq 'research' })))
    $dueOwnerIds = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($recheck in @($dueRechecks)) { [void]$dueOwnerIds.Add([string]$recheck.BacklogId) }
    $dueOwnerCandidates = @($research | Where-Object { $dueOwnerIds.Contains([string]$_.Id) })

    if ($emergency.Count -gt 0) { $selected = $emergency[0]; $lane = 'emergency'; $reason = 'p0-emergency' }
    elseif (-not $ActivationComplete) {
        if ($orderedAll.Count -gt 0) { $selected = $orderedAll[0]; $lane = Get-Lane $selected ([int]$Policy.emergencyPriority) ([string]$Policy.researchIdPattern); $reason = 'legacy-order-before-activation' }
    }
    else {
        $lastNonEmergency = @($Events | Where-Object { [string]$_.Lane -cne 'emergency' } | Sort-Object @{ Expression = { [int]$_.Sequence } } | Select-Object -Last 1)
        $ordinaryGuard = $lastNonEmergency.Count -eq 1 -and [string]$lastNonEmergency[0].Lane -ceq 'research'
        if ($ordinaryGuard -and $ordinary.Count -gt 0) { $selected = $ordinary[0]; $lane = 'ordinary'; $reason = 'ordinary-after-research' }
        elseif ($dueOwnerCandidates.Count -gt 0) { $selected = $dueOwnerCandidates[0]; $lane = 'research'; $reason = 'research-card-owner-due' }
        elseif ($researchDebt -and $research.Count -gt 0) {
            if ($dueCardIds.Count -gt 0) { [void]$reasonCodes.Add('due-card-owner-unavailable'); $debtRetained = $true }
            $selected = $research[0]; $lane = 'research'; $reason = 'research-debt'
        }
        elseif ($researchDebt -and $ordinary.Count -gt 0) { $selected = $ordinary[0]; $lane = 'ordinary'; $reason = 'ordinary-fallback-no-research'; $debtRetained = $true }
        elseif ($ordinary.Count -gt 0) { $selected = $ordinary[0]; $lane = 'ordinary'; $reason = 'ordinary-slot' }
        elseif ($research.Count -gt 0) { $selected = $research[0]; $lane = 'research'; $reason = 'research-only-candidate' }
    }
    [void]$reasonCodes.Add($reason)
    $selectedId = $null
    if ($null -ne $selected) { $selectedId = [string]$selected.Id }
    return [pscustomobject]@{
        SelectedId = $selectedId; Lane = $lane; Reason = $reason; ResearchDebt = [bool]$researchDebt
        DebtRetained = [bool]$debtRetained; OrdinaryCounter = $OrdinaryCounter
        CandidateIds = $candidateIds; CandidateCount = $candidateIds.Count
        ReasonCodes = @($reasonCodes); DueCardIds = @($dueCardIds); ZeroTargetAuditDue = [bool]$zeroTargetAuditDue
    }
}
function Read-Backlog([string]$Text, [datetime]$AsOf) {
    $normalized = $Text.Replace("`r`n", "`n").Replace("`r", "`n")
    $lines = @($normalized.Split([char]10)); $tasks = New-Object System.Collections.ArrayList
    $visible = New-Object 'bool[]' $lines.Count
    $fenceCharacter = $null; $fenceLength = 0
    for ($lineIndex = 0; $lineIndex -lt $lines.Count; $lineIndex++) {
        $fenceMatch = [regex]::Match($lines[$lineIndex], '^(?: {0,3})(?<fence>`{3,}|~{3,})(?<tail>.*)$')
        if ($null -eq $fenceCharacter) {
            if ($fenceMatch.Success) {
                $fenceCharacter = [string]$fenceMatch.Groups['fence'].Value[0]
                $fenceLength = $fenceMatch.Groups['fence'].Value.Length
                $visible[$lineIndex] = $false
            }
            else { $visible[$lineIndex] = $true }
        }
        else {
            $visible[$lineIndex] = $false
            if ($fenceMatch.Success) {
                $candidate = $fenceMatch.Groups['fence'].Value
                $tail = $fenceMatch.Groups['tail'].Value
                if ([string]$candidate[0] -ceq $fenceCharacter -and $candidate.Length -ge $fenceLength -and $tail -match '^\s*$') {
                    $fenceCharacter = $null; $fenceLength = 0
                }
            }
        }
    }
    if ($null -ne $fenceCharacter) { Add-Error 'BACKLOG.mdに閉じていないfenced code blockがあります。' }
    $headerPattern = '^- \[(?<check>[ x])\] \[P(?<priority>[0-3])\]\[R(?<rank>[0-9]{3})\]\[(?<id>[A-Z]+-[0-9]{3})\] (?<title>\S.*)$'
    for ($index = 0; $index -lt $lines.Count; $index++) {
        $line = $lines[$index]
        if (-not $visible[$index]) { continue }
        if ($line -notmatch '^- \[') { continue }
        $match = [regex]::Match($line, $headerPattern)
        if (-not $match.Success) { Add-Error ('BACKLOG.mdのタスク見出しが正規形式ではありません（行{0}）: {1}' -f ($index + 1), $line); continue }
        $fields = @{}; $cursor = $index + 1
        while ($cursor -lt $lines.Count) {
            if ($visible[$cursor] -and ($lines[$cursor] -match '^- \[' -or $lines[$cursor] -match '^## ')) { break }
            $fieldMatch = if ($visible[$cursor]) { [regex]::Match($lines[$cursor], '^  - (?<name>[^:]+):(?: (?<value>.*))?$') } else { $null }
            if ($null -ne $fieldMatch -and $fieldMatch.Success) {
                $name = $fieldMatch.Groups['name'].Value; $value = $fieldMatch.Groups['value'].Value
                if ($fields.ContainsKey($name)) { Add-Error ('BACKLOG.mdの{0}にフィールドが重複しています: {1}' -f $match.Groups['id'].Value, $name) }
                else { $fields[$name] = $value }
            }
            $cursor++
        }
        foreach ($required in @('状態','依存','成果物','受入条件')) { if (-not $fields.ContainsKey($required) -or [string]::IsNullOrWhiteSpace([string]$fields[$required])) { Add-Error ('BACKLOG.mdの{0}に必須フィールドがありません: {1}' -f $match.Groups['id'].Value, $required) } }
        $state = if ($fields.ContainsKey('状態')) { [string]$fields['状態'] } else { '' }
        if (@('ready','in-progress','blocked','done') -cnotcontains $state) { Add-Error ('BACKLOG.mdの{0}の状態が不正です: {1}' -f $match.Groups['id'].Value, $state) }
        $dependencies = @()
        if ($fields.ContainsKey('依存') -and [string]$fields['依存'] -cne 'none') {
            if ([string]$fields['依存'] -cnotmatch '^[A-Z]+-[0-9]{3}(,[A-Z]+-[0-9]{3})*$') { Add-Error ('BACKLOG.mdの{0}の依存が正規形式ではありません: {1}' -f $match.Groups['id'].Value, $fields['依存']) }
            else {
                $dependencies = @(([string]$fields['依存']).Split(','))
                if (@($dependencies | Sort-Object -Unique).Count -ne $dependencies.Count) { Add-Error ('BACKLOG.mdの{0}の依存IDが重複しています。' -f $match.Groups['id'].Value) }
            }
        }
        $completionDate = $null
        if ($fields.ContainsKey('完了日')) { $completionDate = Get-DateValue $fields['完了日'] ('BACKLOG.mdの{0}.完了日' -f $match.Groups['id'].Value) $false }
        $completionRecord = $fields.ContainsKey('完了記録') -and -not [string]::IsNullOrWhiteSpace([string]$fields['完了記録'])
        $checked = $match.Groups['check'].Value -ceq 'x'
        if ($checked -ne ($state -ceq 'done')) { Add-Error ('BACKLOG.mdの{0}はチェック欄と状態doneが一致しません。' -f $match.Groups['id'].Value) }
        if ($state -ceq 'done' -and -not $completionRecord) { Add-Error ('BACKLOG.mdの{0}はdoneですが完了記録がありません。' -f $match.Groups['id'].Value) }
        if ($null -ne $completionDate -and $completionDate -gt $AsOf) { Add-Error ('BACKLOG.mdの{0}の完了日が基準日より未来です。' -f $match.Groups['id'].Value) }
        [void]$tasks.Add([pscustomobject]@{
            Id=$match.Groups['id'].Value; Title=$match.Groups['title'].Value; Priority=[int]$match.Groups['priority'].Value
            Rank=[int]$match.Groups['rank'].Value; Checked=$checked; State=$state; Dependencies=$dependencies
            CompletionDate=$completionDate; CompletionRecord=$completionRecord
        })
        $index = $cursor - 1
    }
    $ids = @{}
    foreach ($task in $tasks) {
        if ($ids.ContainsKey($task.Id)) { Add-Error ('BACKLOG.mdのタスクIDが重複しています: {0}' -f $task.Id) } else { $ids[$task.Id] = $task }
    }
    foreach ($task in $tasks) {
        foreach ($dependency in $task.Dependencies) {
            if ($dependency -ceq $task.Id) { Add-Error ('BACKLOG.mdの{0}が自分自身に依存しています。' -f $task.Id) }
            elseif (-not $ids.ContainsKey($dependency)) { Add-Error ('BACKLOG.mdの{0}が未知の依存IDを参照しています: {1}' -f $task.Id, $dependency) }
            elseif ($task.State -ceq 'done' -and -not (Test-TaskComplete $ids[$dependency] $AsOf)) { Add-Error ('BACKLOG.mdの完了タスク{0}が厳格完了していない{1}に依存しています。' -f $task.Id, $dependency) }
        }
    }
    $inDegree = @{}; $dependents = @{}
    foreach ($task in $tasks) { $inDegree[$task.Id] = 0; $dependents[$task.Id] = New-Object System.Collections.ArrayList }
    foreach ($task in $tasks) {
        foreach ($dependency in $task.Dependencies) {
            if ($dependency -cne $task.Id -and $ids.ContainsKey($dependency)) { $inDegree[$task.Id]++; [void]$dependents[$dependency].Add($task.Id) }
        }
    }
    $queue = New-Object System.Collections.Queue
    foreach ($id in @($ids.Keys | Sort-Object)) { if ($inDegree[$id] -eq 0) { $queue.Enqueue($id) } }
    $processed = 0
    while ($queue.Count -gt 0) {
        $id = [string]$queue.Dequeue(); $processed++
        foreach ($dependent in @($dependents[$id])) { $inDegree[$dependent]--; if ($inDegree[$dependent] -eq 0) { $queue.Enqueue($dependent) } }
    }
    if ($processed -ne $tasks.Count) {
        $cycleIds = @($inDegree.Keys | Where-Object { $inDegree[$_] -gt 0 } | Sort-Object)
        Add-Error ('BACKLOG.mdの依存関係に循環があります: {0}' -f ($cycleIds -join ', '))
    }
    return @($tasks)
}

if ($PrintGeneratedBlock -and $WriteLedger) { Add-Error '-PrintGeneratedBlockと-WriteLedgerは同時に指定できません。'; Stop-IfErrors }
if ($HistoricalAsOf -and $WriteLedger) { Add-Error '-HistoricalAsOfと-WriteLedgerは同時に指定できません。'; Stop-IfErrors }
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { Add-Error 'metadata/task-selection.jsonがありません。'; Stop-IfErrors }
$manifestText = Read-StrictUtf8Text $manifestPath 'metadata/task-selection.json'; Stop-IfErrors
$manifest = ConvertFrom-StrictJson $manifestText 'metadata/task-selection.json'; Stop-IfErrors

$topRequired = @('schemaVersion','asOf','activationTaskId','trackingStartedOn','paths','policy','legacyHistory','events','researchRechecks','fixtures')
[void](Test-Shape $manifest 'root' $topRequired); Stop-IfErrors
[void](Test-Shape $manifest.paths 'paths' @('backlog','coverage','ledger'))
[void](Test-Shape $manifest.policy 'policy' @('ordinarySlots','fastRecheckDays','fieldRecheckDays','zeroTargetAuditDays','emergencyPriority','researchIdPattern','candidateStates'))
[void](Test-Shape $manifest.legacyHistory 'legacyHistory' @('runCount','ordinaryRunCount','researchRunCount','machineReadableOutcomeMissingCount','orderRecoverable','safeInitialOrdinaryCounter','zeroTargetAuditedOn'))
if (-not ($manifest.events -is [System.Array])) { Add-Error 'eventsはJSON配列でなければなりません。' }
if (-not ($manifest.researchRechecks -is [System.Array])) { Add-Error 'researchRechecksはJSON配列でなければなりません。' }
if (-not ($manifest.fixtures -is [System.Array])) { Add-Error 'fixturesはJSON配列でなければなりません。' }
Stop-IfErrors
if (-not (Test-JsonInteger $manifest.schemaVersion) -or $manifest.schemaVersion -ne 1) { Add-Error ('schemaVersionは整数1でなければなりません: {0}' -f $manifest.schemaVersion) }
$asOf = Get-DateValue $manifest.asOf 'asOf' $false
$trackingStartedOn = Get-DateValue $manifest.trackingStartedOn 'trackingStartedOn' $false
try {
    $tokyoTimeZone = [System.TimeZoneInfo]::FindSystemTimeZoneById('Tokyo Standard Time')
    $todayInTokyo = [System.TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $tokyoTimeZone).Date
}
catch {
    try {
        $tokyoTimeZone = [System.TimeZoneInfo]::FindSystemTimeZoneById('Asia/Tokyo')
        $todayInTokyo = [System.TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $tokyoTimeZone).Date
    }
    catch {
        Add-Error 'Tokyo time zone could not be resolved.'
        $todayInTokyo = [datetime]::UtcNow.Date
    }
}
if ($null -ne $asOf -and $asOf -gt $todayInTokyo) { Add-Error 'asOf must not be later than the current date in Japan.' }
elseif (-not $HistoricalAsOf -and $null -ne $asOf -and $asOf -ne $todayInTokyo) { Add-Error 'asOf must equal the current date in Japan; use -HistoricalAsOf for an explicit read-only historical validation.' }
if ($null -ne $trackingStartedOn -and $null -ne $asOf -and $trackingStartedOn -gt $asOf) { Add-Error 'trackingStartedOn must not be later than asOf.' }
if ([string]$manifest.trackingStartedOn -cne '2026-08-13') { Add-Error 'trackingStartedOn must preserve the adoption date 2026-08-13.' }
if (-not ($manifest.activationTaskId -is [string]) -or [string]$manifest.activationTaskId -cnotmatch '^[A-Z]+-[0-9]{3}$') { Add-Error 'activationTaskIdが正規IDではありません。' }
foreach ($pair in @(@('ordinarySlots',3),@('fastRecheckDays',90),@('fieldRecheckDays',365),@('zeroTargetAuditDays',90),@('emergencyPriority',0))) {
    $name=$pair[0]; $expected=[int]$pair[1]
    if (-not (Test-JsonInteger $manifest.policy.$name) -or [int]$manifest.policy.$name -ne $expected) { Add-Error ('policy.{0}は{1}でなければなりません。' -f $name,$expected) }
}
if (-not ($manifest.policy.researchIdPattern -is [string]) -or [string]$manifest.policy.researchIdPattern -cne '^RES-[0-9]{3}$') { Add-Error 'policy.researchIdPatternは^RES-[0-9]{3}$でなければなりません。' }
if (-not ($manifest.policy.candidateStates -is [System.Array]) -or @($manifest.policy.candidateStates | Where-Object { -not ($_ -is [string]) }).Count -gt 0 -or (@($manifest.policy.candidateStates) -join ',') -cne 'ready,in-progress') { Add-Error 'policy.candidateStatesは文字列ready,in-progressの順でなければなりません。' }
foreach ($name in @('runCount','ordinaryRunCount','researchRunCount','machineReadableOutcomeMissingCount','safeInitialOrdinaryCounter')) { if (-not (Test-JsonInteger $manifest.legacyHistory.$name) -or [int]$manifest.legacyHistory.$name -lt 0) { Add-Error ('legacyHistory.{0}は非負整数でなければなりません。' -f $name) } }
if ($manifest.legacyHistory.runCount -ne 35 -or $manifest.legacyHistory.ordinaryRunCount -ne 35 -or $manifest.legacyHistory.researchRunCount -ne 0 -or $manifest.legacyHistory.machineReadableOutcomeMissingCount -ne 28 -or $manifest.legacyHistory.safeInitialOrdinaryCounter -ne 3) { Add-Error 'legacyHistoryの採用時スナップショットはruns=35, ordinary=35, research=0, missing=28, safeCounter=3でなければなりません。' }
if ([int]$manifest.legacyHistory.ordinaryRunCount + [int]$manifest.legacyHistory.researchRunCount -ne [int]$manifest.legacyHistory.runCount) { Add-Error 'legacyHistoryのordinaryRunCountとresearchRunCountの和がrunCountと一致しません。' }
if (-not ($manifest.legacyHistory.orderRecoverable -is [bool]) -or [bool]$manifest.legacyHistory.orderRecoverable) { Add-Error 'legacyHistory.orderRecoverableはfalseでなければなりません。' }
$zeroTargetAuditedOn = Get-DateValue $manifest.legacyHistory.zeroTargetAuditedOn 'legacyHistory.zeroTargetAuditedOn' $true
if ($null -ne $zeroTargetAuditedOn -and $zeroTargetAuditedOn -gt $asOf) { Add-Error 'legacyHistory.zeroTargetAuditedOn must not be later than asOf.' }
if ($manifestText -match '(?i)https?://') { Add-Error 'metadata/task-selection.json must not contain external URLs.' }
Stop-IfErrors

$pathValues = @{ backlog='BACKLOG.md'; coverage='metadata/coverage.json'; ledger='TASK_SELECTION.md' }
foreach ($name in $pathValues.Keys) { if (-not ($manifest.paths.$name -is [string]) -or [string]$manifest.paths.$name -cne $pathValues[$name]) { Add-Error ('paths.{0}は文字列{1}でなければなりません。' -f $name,$pathValues[$name]) } }
$backlogPath=Join-Path $root ([string]$manifest.paths.backlog); $coveragePath=Join-Path $root ([string]$manifest.paths.coverage); $ledgerPath=Join-Path $root ([string]$manifest.paths.ledger)
$backlogText=Read-StrictUtf8Text $backlogPath 'BACKLOG.md'; $coverageText=Read-StrictUtf8Text $coveragePath 'metadata/coverage.json'; Stop-IfErrors
$tasks=Read-Backlog $backlogText $asOf; $coverage=ConvertFrom-StrictJson $coverageText 'metadata/coverage.json'; Stop-IfErrors
$taskById=@{}; foreach($task in $tasks){$taskById[$task.Id]=$task}
$researchTargetCount=@($coverage.mscCoverage | Where-Object {@($_.researchCardIds).Count -gt 0}).Count + @($coverage.educationCoverage | Where-Object {@($_.researchCardIds).Count -gt 0}).Count

$events=New-Object System.Collections.ArrayList; $expectedSequence=1; $previousSelectedOn=$null; $eventRunPaths=@{}
foreach($raw in @($manifest.events)){
    $context='events[{0}]' -f ($expectedSequence-1); if(-not (Test-Shape $raw $context @('sequence','selectedOn','taskId','runPath','lane','outcome','completedOn'))){$expectedSequence++;continue}
    if(-not(Test-JsonInteger $raw.sequence)-or [int]$raw.sequence -ne $expectedSequence){Add-Error ('{0}.sequenceは{1}でなければなりません。' -f $context,$expectedSequence)}
    $selectedOn=Get-DateValue $raw.selectedOn ($context+'.selectedOn') $false; $completedOn=Get-DateValue $raw.completedOn ($context+'.completedOn') $true
    if(-not($raw.lane -is [string])-or @('emergency','ordinary','research') -cnotcontains [string]$raw.lane){Add-Error ($context+'.laneが不正です。')}
    if(-not($raw.outcome -is [string])-or @('completed','partial','blocked','failed') -cnotcontains [string]$raw.outcome){Add-Error ($context+'.outcomeが不正です。')}
    if($null-ne$selectedOn -and ($selectedOn-lt$trackingStartedOn -or $selectedOn-gt$asOf)){Add-Error ($context+'.selectedOnが追跡期間外です。')}
    if($null-ne$selectedOn -and $null-ne$previousSelectedOn -and $selectedOn-lt$previousSelectedOn){Add-Error ($context+'.selectedOnがsequence順に単調非減少ではありません。')}
    if([string]$raw.outcome -ceq 'completed'){
        if($null-eq$completedOn){Add-Error ($context+'.completedOnはcompleted時に必須です。')}
        elseif($completedOn-lt$selectedOn -or $completedOn-gt$asOf){Add-Error ($context+'.completedOnが不正な範囲です。')}
        if($taskById.ContainsKey([string]$raw.taskId)){ $task=$taskById[[string]$raw.taskId]; if(-not(Test-TaskComplete $task $asOf)){Add-Error ($context+'のcompleted taskがBACKLOGで厳格完了ではありません。')} elseif($null-eq$task.CompletionDate -or $task.CompletionDate-ne$completedOn){Add-Error ($context+'.completedOnがBACKLOGの完了日と一致しません。')} }
    } elseif($null-ne$completedOn){Add-Error ($context+'.completedOnはcompleted以外ではnullでなければなりません。')}
    if(-not($raw.taskId -is [string])-or [string]$raw.taskId -cnotmatch '^[A-Z]+-[0-9]{3}$'){Add-Error ($context+'.taskIdが正規IDではありません。')}
    if(-not$taskById.ContainsKey([string]$raw.taskId)){Add-Error ($context+'.taskIdがBACKLOGにありません。')}
    else { $actualLane=Get-Lane $taskById[[string]$raw.taskId] ([int]$manifest.policy.emergencyPriority) ([string]$manifest.policy.researchIdPattern); if($actualLane-cne[string]$raw.lane){Add-Error ('{0}.laneがタスク分類と一致しません: expected={1}' -f $context,$actualLane)} }
    $runPath=[string]$raw.runPath; $runMatch=[regex]::Match($runPath,'^ops/runs/(?<date>\d{4}-\d{2}-\d{2})-(?<id>[A-Z]+-[0-9]{3})(?:-(?<ordinal>[2-9][0-9]*))?\.md$')
    if(-not($raw.runPath -is [string])-or-not$runMatch.Success){Add-Error ($context+'.runPathが正規形式ではありません。')}
    else{
        if($runMatch.Groups['date'].Value-cne[string]$raw.selectedOn-or$runMatch.Groups['id'].Value-cne[string]$raw.taskId){Add-Error ($context+'.runPathがselectedOn/taskIdと一致しません。')}
        if($eventRunPaths.ContainsKey($runPath)){Add-Error ($context+'.runPathが別イベントと重複しています。')}else{$eventRunPaths[$runPath]=$true}
        $runFullPath=Join-Path $root ($runPath.Replace('/',[IO.Path]::DirectorySeparatorChar))
        if(-not(Test-Path -LiteralPath $runFullPath -PathType Leaf)){Add-Error ($context+'.runPathが存在しません。')}
        else{
            $runText=Read-StrictUtf8Text $runFullPath $runPath
            if($null-ne$runText){
                $runText=$runText.Replace("`r`n","`n").Replace("`r","`n")
                $sequenceMatches=[regex]::Matches($runText,'(?m)^- 選択イベント: (?<value>[1-9][0-9]*)\s*$')
                $outcomeMatches=[regex]::Matches($runText,'(?m)^- 結果: (?<value>completed|partial|blocked|failed)\s*$')
                if($sequenceMatches.Count-ne1-or[int]$sequenceMatches[0].Groups['value'].Value-ne[int]$raw.sequence){Add-Error ($context+'.runPathの選択イベントがsequenceと一致しません。')}
                if($outcomeMatches.Count-ne1-or$outcomeMatches[0].Groups['value'].Value-cne[string]$raw.outcome){Add-Error ($context+'.runPathの結果がoutcomeと一致しません。')}
            }
        }
    }
    [void]$events.Add([pscustomobject]@{Sequence=[int]$raw.sequence;SelectedOn=$selectedOn;TaskId=[string]$raw.taskId;RunPath=$runPath;Lane=[string]$raw.lane;Outcome=[string]$raw.outcome;CompletedOn=$completedOn});$expectedSequence++
    if($null-ne$selectedOn){$previousSelectedOn=$selectedOn}
}
$activationRunPath='ops/runs/{0}-{1}.md' -f $manifest.trackingStartedOn,$manifest.activationTaskId
if(-not$eventRunPaths.ContainsKey($activationRunPath)){Add-Error ('採用イベントのrunPathがeventsにありません: {0}' -f $activationRunPath)}
$runsDirectory=Join-Path $root 'ops\runs'
foreach($runFile in @(Get-ChildItem -LiteralPath $runsDirectory -File -Filter '*.md')){
    $nameMatch=[regex]::Match($runFile.Name,'^(?<date>\d{4}-\d{2}-\d{2})-(?<id>[A-Z]+-[0-9]{3})(?:-(?<ordinal>[2-9][0-9]*))?\.md$')
    if(-not$nameMatch.Success){
        if($runFile.Name-match'^(?<date>\d{4}-\d{2}-\d{2})-' ){
            $nameDate=Get-DateValue $Matches['date'] ('ops/runs/'+$runFile.Name) $false
            if($null-ne$nameDate-and$nameDate-ge$trackingStartedOn){Add-Error ('採用日以後の実行記録名が正規形式ではありません: {0}' -f $runFile.Name)}
        }
        continue
    }
    $runDate=Get-DateValue $nameMatch.Groups['date'].Value ('ops/runs/'+$runFile.Name) $false
    $relative='ops/runs/'+$runFile.Name
    $mustRegister=$null-ne$runDate-and$runDate-gt$trackingStartedOn
    if($null-ne$runDate-and$runDate-eq$trackingStartedOn){
        $candidateRunText=Read-StrictUtf8Text $runFile.FullName $relative
        if($null-ne$candidateRunText-and$candidateRunText-match'(?m)^- 選択イベント: [1-9][0-9]*\s*$'){$mustRegister=$true}
    }
    if($mustRegister-and-not$eventRunPaths.ContainsKey($relative)){Add-Error ('採用後の実行記録がeventsに登録されていません: {0}' -f $relative)}
}

$rechecks=New-Object System.Collections.ArrayList; $seenCards=@{}
foreach($raw in @($manifest.researchRechecks)){
    $context='researchRechecks[{0}]' -f $rechecks.Count; if(-not(Test-Shape $raw $context @('cardId','kind','checkedOn','dueOn','backlogId'))){continue}
    if([string]$raw.cardId -cnotmatch '^[A-Z][A-Z0-9-]*$'){Add-Error ($context+'.cardIdが正規形式ではありません。')} elseif($seenCards.ContainsKey([string]$raw.cardId)){Add-Error ($context+'.cardIdが重複しています。')}else{$seenCards[[string]$raw.cardId]=$true}
    if(@('fast','field') -cnotcontains [string]$raw.kind){Add-Error ($context+'.kindが不正です。')}
    if([string]$raw.backlogId -cnotmatch '^RES-[0-9]{3}$' -or -not$taskById.ContainsKey([string]$raw.backlogId)){Add-Error ($context+'.backlogIdは実在するRES IDでなければなりません。')}
    elseif(Test-TaskComplete $taskById[[string]$raw.backlogId] $asOf){Add-Error ($context+'.backlogIdは完了済みタスクを指せません。完了前に未完了の後続RESへ引き継いでください。')}
    $checkedOn=Get-DateValue $raw.checkedOn ($context+'.checkedOn') $false;$dueOn=Get-DateValue $raw.dueOn ($context+'.dueOn') $false
    $limit=if([string]$raw.kind-ceq'fast'){[int]$manifest.policy.fastRecheckDays}else{[int]$manifest.policy.fieldRecheckDays}
    if($null-ne$checkedOn-and$checkedOn-gt$asOf){Add-Error ($context+'.checkedOnが基準日より未来です。')}
    if($null-ne$checkedOn-and$null-ne$dueOn-and($dueOn-le$checkedOn-or$dueOn-gt$checkedOn.AddDays($limit))){Add-Error ('{0}.dueOnはcheckedOnより後、かつ{1}日以内でなければなりません。' -f $context,$limit)}
    [void]$rechecks.Add([pscustomobject]@{CardId=[string]$raw.cardId;Kind=[string]$raw.kind;CheckedOn=$checkedOn;DueOn=$dueOn;BacklogId=[string]$raw.backlogId})
}
Stop-IfErrors
$ordinaryCounter=Get-OrdinaryCounter ([int]$manifest.legacyHistory.safeInitialOrdinaryCounter) @($events) ([int]$manifest.policy.ordinarySlots)
$activationComplete=$taskById.ContainsKey([string]$manifest.activationTaskId)-and(Test-TaskComplete $taskById[[string]$manifest.activationTaskId] $asOf)
$actual=Select-Task @($tasks) $asOf $researchTargetCount $ordinaryCounter $zeroTargetAuditedOn @($events) @($rechecks) $activationComplete $manifest.policy

$requiredFixtureIds=@(
    'activation-not-complete-uses-legacy-order','completed-dependency-without-date-is-legacy-compatible',
    'counter-three-selects-research','counter-two-selects-ordinary','emergency-does-not-consume-post-research-guard',
    'fast-recheck-due-today','fast-recheck-due-tomorrow','field-recheck-due-today','field-recheck-due-tomorrow',
    'future-completion-does-not-open-dependency','incomplete-dependency-is-closed','no-candidate-requests-blocked-audit',
    'ordinary-failed-still-consumes-slot','ordinary-in-progress-precedes-ready','p0-overrides-research-debt',
    'positive-coverage-target-waits-for-slot-or-due-date','post-research-forces-one-ordinary-slot',
    'priority-rank-id-and-permutation-determinism','research-blocked-keeps-debt-and-guard',
    'research-in-progress-precedes-ready','research-missing-falls-back-and-keeps-debt','unknown-history-is-safe-counter-three',
    'zero-target-audit-due-today','zero-target-audit-due-tomorrow','zero-target-without-audit-selects-res001',
    'due-card-selects-registered-owner','due-card-owner-unavailable-falls-back-and-keeps-debt',
    'multiple-due-owners-use-lane-order','post-research-guard-precedes-due-owner','p0-precedes-due-owner',
    'current-real-snapshot'
)
$fixtureCount=0;$fixtureIds=@{};$syntheticFixtureCount=0;$currentFixtureCount=0
$knownReasonCodes=@('ordinary-slots-due','zero-target-audit-due','research-card-due','due-card-owner-unavailable','p0-emergency','legacy-order-before-activation','ordinary-after-research','research-card-owner-due','research-debt','ordinary-fallback-no-research','ordinary-slot','research-only-candidate','blocked-audit')
foreach($fixture in @($manifest.fixtures)){
    $fixtureCount++;$context='fixtures[{0}]' -f ($fixtureCount-1)
    if(-not(Test-Shape $fixture $context @('id','kind','expected') @('asOf','coverageResearchTargetCount','bootstrap','history','tasks','permutationDeterminism','activationComplete','researchRechecks'))){continue}
    if(-not($fixture.id-is[string])-or[string]$fixture.id-cnotmatch'^[a-z0-9-]+$'){Add-Error ($context+'.idが正規形式の文字列ではありません。')}elseif($fixtureIds.ContainsKey([string]$fixture.id)){Add-Error ($context+'.idが重複しています。')}else{$fixtureIds[[string]$fixture.id]=$true}
    if(-not($fixture.kind-is[string])-or@('synthetic','current')-cnotcontains[string]$fixture.kind){Add-Error ($context+'.kindはsyntheticまたはcurrentの文字列でなければなりません。');continue}
    [void](Test-Shape $fixture.expected ($context+'.expected') @('selectedId','lane','researchDebt','ordinaryCounter','researchTargetCount','debtRetained','candidateIds') @('reason','reasonCodes','dueCardIds','zeroTargetAuditDue'))
    $expected=$fixture.expected
    if($null-ne$expected.selectedId-and(-not($expected.selectedId-is[string])-or[string]$expected.selectedId-cnotmatch'^[A-Z]+-[0-9]{3}$')){Add-Error ($context+'.expected.selectedIdがnullまたは正規IDではありません。')}
    if(-not($expected.lane-is[string])-or@('none','emergency','ordinary','research')-cnotcontains[string]$expected.lane){Add-Error ($context+'.expected.laneが不正です。')}
    foreach($booleanName in @('researchDebt','debtRetained')){if(-not($expected.$booleanName-is[bool])){Add-Error ('{0}.expected.{1}はbooleanでなければなりません。' -f $context,$booleanName)}}
    if((Has-Property $expected 'zeroTargetAuditDue')-and-not($expected.zeroTargetAuditDue-is[bool])){Add-Error ($context+'.expected.zeroTargetAuditDueはbooleanでなければなりません。')}
    foreach($integerName in @('ordinaryCounter','researchTargetCount')){if(-not(Test-JsonInteger $expected.$integerName)-or[int]$expected.$integerName-lt0){Add-Error ('{0}.expected.{1}は非負整数でなければなりません。' -f $context,$integerName)}}
    if(-not($expected.candidateIds-is[System.Array])){Add-Error ($context+'.expected.candidateIdsは配列でなければなりません。')}
    foreach($arrayName in @('reasonCodes','dueCardIds')){if((Has-Property $expected $arrayName)-and-not($expected.$arrayName-is[System.Array])){Add-Error ('{0}.expected.{1}は配列でなければなりません。' -f $context,$arrayName)}}
    if($expected.candidateIds-is[System.Array]){foreach($id in @($expected.candidateIds)){if(-not($id-is[string])-or[string]$id-cnotmatch'^[A-Z]+-[0-9]{3}$'){Add-Error ($context+'.expected.candidateIdsに不正なIDがあります。')}}}
    if((Has-Property $expected 'reasonCodes')-and$expected.reasonCodes-is[System.Array]){foreach($code in @($expected.reasonCodes)){if(-not($code-is[string])-or$knownReasonCodes-cnotcontains[string]$code){Add-Error ($context+'.expected.reasonCodesに未知のコードがあります。')}}}
    if((Has-Property $expected 'dueCardIds')-and$expected.dueCardIds-is[System.Array]){foreach($id in @($expected.dueCardIds)){if(-not($id-is[string])-or[string]$id-cnotmatch'^[A-Z][A-Z0-9-]*$'){Add-Error ($context+'.expected.dueCardIdsに不正なIDがあります。')}}}
    if([string]$fixture.kind-ceq'current'){
        $currentFixtureCount++
        [void](Test-Shape $fixture $context @('id','kind','expected'))
        $result=$actual;$fixtureTarget=$researchTargetCount
    }
    else{
        $syntheticFixtureCount++
        [void](Test-Shape $fixture $context @('id','kind','asOf','coverageResearchTargetCount','bootstrap','history','tasks','expected') @('permutationDeterminism','activationComplete','researchRechecks'))
        $fixtureAsOf=Get-DateValue $fixture.asOf ($context+'.asOf') $false
        if(-not(Test-JsonInteger $fixture.coverageResearchTargetCount)-or[int]$fixture.coverageResearchTargetCount-lt0){Add-Error ($context+'.coverageResearchTargetCountは非負整数でなければなりません。')}
        if(-not($fixture.history-is[System.Array])){Add-Error ($context+'.historyは配列でなければなりません。')}
        if(-not($fixture.tasks-is[System.Array])){Add-Error ($context+'.tasksは配列でなければなりません。')}
        if((Has-Property $fixture 'permutationDeterminism')-and-not($fixture.permutationDeterminism-is[bool])){Add-Error ($context+'.permutationDeterminismはbooleanでなければなりません。')}
        if((Has-Property $fixture 'activationComplete')-and-not($fixture.activationComplete-is[bool])){Add-Error ($context+'.activationCompleteはbooleanでなければなりません。')}
        if((Has-Property $fixture 'researchRechecks')-and-not($fixture.researchRechecks-is[System.Array])){Add-Error ($context+'.researchRechecksは配列でなければなりません。')}
        if(-not(Test-Shape $fixture.bootstrap ($context+'.bootstrap') @('ordinaryCounter','zeroTargetAuditedOn'))){continue}
        if(-not(Test-JsonInteger $fixture.bootstrap.ordinaryCounter)-or[int]$fixture.bootstrap.ordinaryCounter-lt0-or[int]$fixture.bootstrap.ordinaryCounter-gt[int]$manifest.policy.ordinarySlots){Add-Error ($context+'.bootstrap.ordinaryCounterが範囲内の整数ではありません。')}
        $fixtureZero=Get-DateValue $fixture.bootstrap.zeroTargetAuditedOn ($context+'.bootstrap.zeroTargetAuditedOn') $true
        $fixtureTasks=New-Object System.Collections.ArrayList;$fixtureTaskIds=@{}
        foreach($rawTask in @($fixture.tasks)){
            $taskContext=$context+'.tasks['+$fixtureTasks.Count+']'
            if(-not(Test-Shape $rawTask $taskContext @('id','priority','rank','checked','state','dependencies','completionDate','completionRecord'))){continue}
            if(-not($rawTask.id-is[string])-or[string]$rawTask.id-cnotmatch'^[A-Z]+-[0-9]{3}$'){Add-Error ($taskContext+'.idが不正です。')}elseif($fixtureTaskIds.ContainsKey([string]$rawTask.id)){Add-Error ($taskContext+'.idが重複しています。')}else{$fixtureTaskIds[[string]$rawTask.id]=$true}
            if(-not(Test-JsonInteger $rawTask.priority)-or[int]$rawTask.priority-lt0-or[int]$rawTask.priority-gt3){Add-Error ($taskContext+'.priorityは0から3の整数でなければなりません。')}
            if(-not(Test-JsonInteger $rawTask.rank)-or[int]$rawTask.rank-lt0-or[int]$rawTask.rank-gt999){Add-Error ($taskContext+'.rankは0から999の整数でなければなりません。')}
            if(-not($rawTask.checked-is[bool])){Add-Error ($taskContext+'.checkedはbooleanでなければなりません。')}
            if(-not($rawTask.state-is[string])-or@('ready','in-progress','blocked','done')-cnotcontains[string]$rawTask.state){Add-Error ($taskContext+'.stateが不正です。')}
            if(-not($rawTask.dependencies-is[System.Array])){Add-Error ($taskContext+'.dependenciesは配列でなければなりません。')}
            else{foreach($dependency in @($rawTask.dependencies)){if(-not($dependency-is[string])-or[string]$dependency-cnotmatch'^[A-Z]+-[0-9]{3}$'){Add-Error ($taskContext+'.dependenciesに不正なIDがあります。')}}}
            if(-not($rawTask.completionRecord-is[bool])){Add-Error ($taskContext+'.completionRecordはbooleanでなければなりません。')}
            $cd=Get-DateValue $rawTask.completionDate ($taskContext+'.completionDate') $true
            if($rawTask.checked-ne([string]$rawTask.state-ceq'done')){Add-Error ($taskContext+'.checkedとstate doneが一致しません。')}
            if([string]$rawTask.state-ceq'done'-and-not[bool]$rawTask.completionRecord){Add-Error ($taskContext+'.doneにはcompletionRecord=trueが必要です。')}
            [void]$fixtureTasks.Add([pscustomobject]@{Id=[string]$rawTask.id;Priority=[int]$rawTask.priority;Rank=[int]$rawTask.rank;Checked=[bool]$rawTask.checked;State=[string]$rawTask.state;Dependencies=@($rawTask.dependencies);CompletionDate=$cd;CompletionRecord=[bool]$rawTask.completionRecord})
        }
        foreach($task in $fixtureTasks){foreach($dependency in @($task.Dependencies)){if(-not$fixtureTaskIds.ContainsKey([string]$dependency)){Add-Error ('{0}: fixture task {1} has unknown dependency {2}.' -f $context,$task.Id,$dependency)}}}
        $mockEvents=New-Object System.Collections.ArrayList;$seq=1;$counter=[int]$fixture.bootstrap.ordinaryCounter
        foreach($rawHistory in @($fixture.history)){
            $historyContext=$context+'.history['+($seq-1)+']'
            if(-not(Test-Shape $rawHistory $historyContext @('taskId','lane','completedOn') @('outcome'))){continue}
            if(-not($rawHistory.taskId-is[string])-or[string]$rawHistory.taskId-cnotmatch'^[A-Z]+-[0-9]{3}$'){Add-Error ($historyContext+'.taskIdが不正です。')}
            if(-not($rawHistory.lane-is[string])-or@('unknown','emergency','ordinary','research')-cnotcontains[string]$rawHistory.lane){Add-Error ($historyContext+'.laneが不正です。')}
            $historyDate=Get-DateValue $rawHistory.completedOn ($historyContext+'.completedOn') $true
            $lane=[string]$rawHistory.lane
            if($lane-ceq'unknown'){$counter=[int]$manifest.policy.ordinarySlots;continue}
            $mockOutcome='completed';if((Has-Property $rawHistory 'outcome')){if(-not($rawHistory.outcome-is[string])-or@('completed','partial','blocked','failed')-cnotcontains[string]$rawHistory.outcome){Add-Error ($historyContext+'.outcomeが不正です。')}else{$mockOutcome=[string]$rawHistory.outcome}}
            if($mockOutcome-ceq'completed'-and$null-eq$historyDate){Add-Error ($historyContext+'.completedOnはcompletedで必須です。')}
            if($mockOutcome-cne'completed'-and$null-ne$historyDate){Add-Error ($historyContext+'.completedOnはcompleted以外でnullでなければなりません。')}
            [void]$mockEvents.Add([pscustomobject]@{Sequence=$seq;Lane=$lane;Outcome=$mockOutcome});$seq++
        }
        $counter=Get-OrdinaryCounter $counter @($mockEvents) ([int]$manifest.policy.ordinarySlots)
        $fixtureRechecks=New-Object System.Collections.ArrayList;$fixtureCardIds=@{};$rawFixtureRechecks=@()
        if((Has-Property $fixture 'researchRechecks')){$rawFixtureRechecks=@($fixture.researchRechecks)}
        foreach($rr in $rawFixtureRechecks){
            $recheckContext=$context+'.researchRechecks['+$fixtureRechecks.Count+']'
            if(-not(Test-Shape $rr $recheckContext @('cardId','kind','checkedOn','dueOn','backlogId'))){continue}
            if(-not($rr.cardId-is[string])-or[string]$rr.cardId-cnotmatch'^[A-Z][A-Z0-9-]*$'){Add-Error ($recheckContext+'.cardIdが不正です。')}elseif($fixtureCardIds.ContainsKey([string]$rr.cardId)){Add-Error ($recheckContext+'.cardIdが重複しています。')}else{$fixtureCardIds[[string]$rr.cardId]=$true}
            if(-not($rr.kind-is[string])-or@('fast','field')-cnotcontains[string]$rr.kind){Add-Error ($recheckContext+'.kindが不正です。')}
            if(-not($rr.backlogId-is[string])-or[string]$rr.backlogId-cnotmatch'^RES-[0-9]{3}$'){Add-Error ($recheckContext+'.backlogIdが不正です。')}
            elseif(-not$fixtureTaskIds.ContainsKey([string]$rr.backlogId)){Add-Error ($recheckContext+'.backlogIdがfixture tasksにありません。')}
            $checked=Get-DateValue $rr.checkedOn ($recheckContext+'.checkedOn') $false;$due=Get-DateValue $rr.dueOn ($recheckContext+'.dueOn') $false
            $limit=if([string]$rr.kind-ceq'fast'){[int]$manifest.policy.fastRecheckDays}else{[int]$manifest.policy.fieldRecheckDays}
            if($null-ne$checked-and$null-ne$due-and$due-ne$checked.AddDays($limit)){Add-Error ($recheckContext+'.dueOnが周期境界と一致しません。')}
            [void]$fixtureRechecks.Add([pscustomobject]@{CardId=[string]$rr.cardId;Kind=[string]$rr.kind;CheckedOn=$checked;DueOn=$due;BacklogId=[string]$rr.backlogId})
        }
        $active=$true;if((Has-Property $fixture 'activationComplete')){$active=[bool]$fixture.activationComplete}
        $fixtureTarget=[int]$fixture.coverageResearchTargetCount;$result=Select-Task @($fixtureTasks) $fixtureAsOf $fixtureTarget $counter $fixtureZero @($mockEvents) @($fixtureRechecks) $active $manifest.policy
        if((Has-Property $fixture 'permutationDeterminism')-and[bool]$fixture.permutationDeterminism){$reverse=@($fixtureTasks);[array]::Reverse($reverse);$again=Select-Task $reverse $fixtureAsOf $fixtureTarget $counter $fixtureZero @($mockEvents) @($fixtureRechecks) $active $manifest.policy;if(($again|ConvertTo-Json -Depth 8 -Compress)-cne($result|ConvertTo-Json -Depth 8 -Compress)){Add-Error ($context+'の順列決定性が破れています。')}}
    }
    if([string]$fixture.kind-ceq'current'){
        foreach($name in @('reasonCodes','dueCardIds','zeroTargetAuditDue')){if(-not(Has-Property $expected $name)){Add-Error ('{0}.expectedはcurrent snapshotで{1}を必須とします。' -f $context,$name)}}
    }
    $checks=@{selectedId=$result.SelectedId;lane=$result.Lane;researchDebt=$result.ResearchDebt;ordinaryCounter=$result.OrdinaryCounter;researchTargetCount=$fixtureTarget;debtRetained=$result.DebtRetained}
    if((Has-Property $expected 'zeroTargetAuditDue')){$checks['zeroTargetAuditDue']=$result.ZeroTargetAuditDue}
    foreach($name in $checks.Keys){$expectedValue=$expected.$name;if($null-eq$expectedValue){if($null-ne$checks[$name]){Add-Error ('fixture {0}: {1} expected=null actual={2}' -f $fixture.id,$name,$checks[$name])}}elseif($checks[$name]-cne$expectedValue){Add-Error ('fixture {0}: {1} expected={2} actual={3}' -f $fixture.id,$name,$expectedValue,$checks[$name])}}
    foreach($arrayName in @('candidateIds','reasonCodes','dueCardIds')){if($arrayName-ceq'candidateIds'-or(Has-Property $expected $arrayName)){$actualArray=switch($arrayName){'candidateIds'{@($result.CandidateIds)}'reasonCodes'{@($result.ReasonCodes)}'dueCardIds'{@($result.DueCardIds)}};if((@($expected.$arrayName)-join',')-cne($actualArray-join',')){Add-Error ('fixture {0}: {1} expected={2} actual={3}' -f $fixture.id,$arrayName,(@($expected.$arrayName)-join','),($actualArray-join','))}}}
    if((Has-Property $expected 'reason')-and(-not($expected.reason-is[string])-or[string]$expected.reason-cne$result.Reason)){Add-Error ('fixture {0}: reason expected={1} actual={2}' -f $fixture.id,$expected.reason,$result.Reason)}
}
$actualFixtureIds=@($fixtureIds.Keys|Sort-Object);$expectedFixtureIds=@($requiredFixtureIds|Sort-Object)
if(($actualFixtureIds-join',')-cne($expectedFixtureIds-join',')){Add-Error ('fixture ID集合が固定集合と一致しません: expected={0}; actual={1}' -f ($expectedFixtureIds-join','),($actualFixtureIds-join','))}
if($fixtureCount-ne31-or$syntheticFixtureCount-ne30-or$currentFixtureCount-ne1){Add-Error ('fixture件数はtotal=31, synthetic=30, current=1でなければなりません: total={0}, synthetic={1}, current={2}' -f $fixtureCount,$syntheticFixtureCount,$currentFixtureCount)}
Stop-IfErrors

$selectedLabel=if($null-eq$actual.SelectedId){'none'}else{$actual.SelectedId}
$generated=New-Object System.Collections.ArrayList
[void]$generated.Add(('基準日: {0}' -f $manifest.asOf));[void]$generated.Add('');[void]$generated.Add('## 現在の判定');[void]$generated.Add('')
[void]$generated.Add('| 項目 | 値 |');[void]$generated.Add('|---|---|')
[void]$generated.Add(('| タスク総数 | {0} |' -f $tasks.Count));[void]$generated.Add(('| 候補数 | {0} |' -f $actual.CandidateCount));[void]$generated.Add(('| 研究更新対象数 | {0} |' -f $researchTargetCount));[void]$generated.Add(('| 通常枠カウンター | {0} / {1} |' -f $ordinaryCounter,$manifest.policy.ordinarySlots));[void]$generated.Add(('| 研究負債 | {0} |' -f ([string]$actual.ResearchDebt).ToLowerInvariant()));[void]$generated.Add(('| 選択 | {0} |' -f $selectedLabel));[void]$generated.Add(('| レーン | {0} |' -f $actual.Lane));[void]$generated.Add(('| 理由 | {0} |' -f $actual.Reason));[void]$generated.Add(('| 原因コード | {0} |' -f (@($actual.ReasonCodes)-join ', ')));[void]$generated.Add(('| 期限到来カード | {0} |' -f $(if(@($actual.DueCardIds).Count-eq0){'—'}else{@($actual.DueCardIds)-join', '})));[void]$generated.Add(('| 研究対象0件の棚卸し期限 | {0} |' -f ([string]$actual.ZeroTargetAuditDue).ToLowerInvariant()));[void]$generated.Add('')
[void]$generated.Add('## 運用規則');[void]$generated.Add('');[void]$generated.Add(('- 通常タスク{0}枠ごとに研究負債を発生させる。' -f $manifest.policy.ordinarySlots));[void]$generated.Add(('- 研究更新対象0件の監査周期と高速再確認は{0}日、分野再確認は{1}日を上限とする。' -f $manifest.policy.fastRecheckDays,$manifest.policy.fieldRecheckDays));[void]$generated.Add('- P0は緊急レーンとして常に先行し、通常枠カウンターと研究直後ガードを消費しない。');[void]$generated.Add('- 研究実行の直後は、P0を挟んでも通常候補を1枠選ぶ。研究候補がなければ通常へフォールバックし、研究負債を保持する。');[void]$generated.Add('- 研究直後の通常枠を守った後、期限到来カードの候補となる担当RESを一般の研究順序より先にする。担当が候補でなければ期限負債を保持する。');[void]$generated.Add('- 各レーン内ではin-progressを先にし、その後P、R、IDの順で比較して一回に1件だけ選ぶ。');[void]$generated.Add('')
[void]$generated.Add('## 候補（従来比較順）');[void]$generated.Add('');[void]$generated.Add('| 順位 | ID | レーン | P | R | 状態 |');[void]$generated.Add('|---:|---|---|---:|---:|---|')
$position=1;foreach($id in $actual.CandidateIds){$task=$taskById[$id];$taskLane=Get-Lane $task ([int]$manifest.policy.emergencyPriority) ([string]$manifest.policy.researchIdPattern);[void]$generated.Add(('| {0} | {1} | {2} | {3} | {4:D3} | {5} |' -f $position,$id,$taskLane,$task.Priority,$task.Rank,$task.State));$position++}
[void]$generated.Add('');[void]$generated.Add('## 履歴');[void]$generated.Add('');[void]$generated.Add('| sequence | 選択日 | ID | 実行記録 | レーン | 結果 | 完了日 |');[void]$generated.Add('|---:|---|---|---|---|---|---|')
foreach($event in $events){$completed=if($null-eq$event.CompletedOn){'—'}else{$event.CompletedOn.ToString('yyyy-MM-dd')};[void]$generated.Add(('| {0} | {1} | {2} | [{3}]({3}) | {4} | {5} | {6} |' -f $event.Sequence,$event.SelectedOn.ToString('yyyy-MM-dd'),$event.TaskId,$event.RunPath,$event.Lane,$event.Outcome,$completed))}
[void]$generated.Add('');[void]$generated.Add(('組込みfixture: {0}件、すべて実データと同じ選択関数で検証。' -f $fixtureCount))
$body=$generated -join [string][char]10;$start='<!-- BEGIN GENERATED TASK SELECTION -->';$end='<!-- END GENERATED TASK SELECTION -->';$block=$start+[char]10+$body+[char]10+$end
if($PrintGeneratedBlock){Write-Output $block;Write-Host ('生成ブロックを出力しました: tasks={0}, candidates={1}, targets={2}, fixtures={3}, selected={4}' -f $tasks.Count,$actual.CandidateCount,$researchTargetCount,$fixtureCount,$selectedLabel);exit 0}
if($WriteLedger){$newText=@('# 作業選択台帳','','この台帳の生成範囲は `metadata/task-selection.json`、`BACKLOG.md`、`metadata/coverage.json` を正本とします。手作業で表を変更せず、正本を更新してから専用検証器を実行してください。','',$block,'')-join[char]10;if(Test-Path -LiteralPath $ledgerPath){$old=Read-StrictUtf8Text $ledgerPath 'TASK_SELECTION.md';Stop-IfErrors;$old=$old.Replace("`r`n","`n").Replace("`r","`n");$pattern=[regex]::Escape($start)+'.*?'+[regex]::Escape($end);$matches=[regex]::Matches($old,$pattern,[Text.RegularExpressions.RegexOptions]::Singleline);if($matches.Count-ne1){Add-Error 'TASK_SELECTION.mdの生成マーカーは開始・終了各1件必要です。';Stop-IfErrors};$newText=$old.Substring(0,$matches[0].Index)+$block+$old.Substring($matches[0].Index+$matches[0].Length)};[IO.File]::WriteAllText($ledgerPath,$newText,(New-Object Text.UTF8Encoding($false)));Write-Host ('TASK_SELECTION.mdを更新しました: tasks={0}, candidates={1}, targets={2}, fixtures={3}, selected={4}' -f $tasks.Count,$actual.CandidateCount,$researchTargetCount,$fixtureCount,$selectedLabel);exit 0}
if(-not(Test-Path -LiteralPath $ledgerPath -PathType Leaf)){Add-Error 'TASK_SELECTION.mdがありません。-WriteLedgerで生成してください。'}else{$ledger=Read-StrictUtf8Text $ledgerPath 'TASK_SELECTION.md';if($null-ne$ledger){$ledger=$ledger.Replace("`r`n","`n").Replace("`r","`n");$expected=$block;if(-not$ledger.Contains($expected)){Add-Error 'TASK_SELECTION.mdの生成ブロックが正本からの決定的出力と一致しません。'};$sc=[regex]::Matches($ledger,[regex]::Escape($start)).Count;$ec=[regex]::Matches($ledger,[regex]::Escape($end)).Count;if($sc-ne1-or$ec-ne1){Add-Error ('TASK_SELECTION.mdの生成マーカー数が不正です: begin={0}, end={1}' -f $sc,$ec)}}}
Stop-IfErrors
Write-Host ('作業選択検証に成功しました: tasks={0}, candidates={1}, targets={2}, fixtures={3}, selected={4}, lane={5}' -f $tasks.Count,$actual.CandidateCount,$researchTargetCount,$fixtureCount,$selectedLabel,$actual.Lane)
exit 0
