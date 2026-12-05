[CmdletBinding()]
param()

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

try {
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
}
catch {
    # 出力エンコーディングを変更できないホストでも検証は続行する。
}

$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$rootPrefix = $root.TrimEnd([char[]]@('\', '/')) + [System.IO.Path]::DirectorySeparatorChar
$manifestPath = Join-Path $root 'metadata\dependencies.json'
$summaryPath = Join-Path $root 'book\SUMMARY.md'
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

function Add-Error {
    param([Parameter(Mandatory = $true)][string]$Message)
    [void]$errors.Add($Message)
}

function Test-ObjectProperty {
    param(
        [Parameter(Mandatory = $true)]$Object,
        [Parameter(Mandatory = $true)][string]$Name
    )
    return @($Object.PSObject.Properties.Name) -contains $Name
}

function Stop-IfErrors {
    if ($errors.Count -gt 0) {
        foreach ($message in $errors) {
            Write-Host ('[ERROR] {0}' -f $message)
        }
        Write-Host ('依存関係検証に失敗しました: error={0}' -f $errors.Count)
        exit 1
    }
}

function Get-RepositoryPath {
    param([Parameter(Mandatory = $true)][string]$FullName)
    $full = [System.IO.Path]::GetFullPath($FullName)
    if ($full.Equals($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        return ''
    }
    if (-not $full.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }
    return $full.Substring($rootPrefix.Length).Replace('\', '/')
}

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    Write-Host '[ERROR] metadata/dependencies.json がありません。'
    exit 1
}

try {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
}
catch {
    Write-Host ('[ERROR] 依存関係JSONを解析できません: {0}' -f $_.Exception.Message)
    exit 1
}

$requiredManifestProperties = @('schemaVersion', 'entryId', 'frontierId', 'navigationPath', 'nodes')
foreach ($property in $requiredManifestProperties) {
    if (-not (Test-ObjectProperty -Object $manifest -Name $property)) {
        Add-Error ('依存関係JSONに必須プロパティがありません: {0}' -f $property)
    }
}
Stop-IfErrors

if (-not (Test-JsonInteger $manifest.schemaVersion)) {
    Add-Error 'schemaVersionは整数でなければなりません。'
}
foreach ($property in @('entryId', 'frontierId', 'navigationPath')) {
    if (-not ($manifest.$property -is [string]) -or [string]::IsNullOrWhiteSpace([string]$manifest.$property)) {
        Add-Error ('{0}は空でない文字列でなければなりません。' -f $property)
    }
}
if (-not ($manifest.nodes -is [System.Array])) {
    Add-Error 'nodesはJSON配列でなければなりません。'
}
Stop-IfErrors

if ($manifest.schemaVersion -ne 1) {
    Add-Error ('未対応のschemaVersionです: {0}' -f $manifest.schemaVersion)
}

$nodes = @($manifest.nodes)
if ($nodes.Count -eq 0) {
    Add-Error 'nodesが空です。'
}
for ($index = 0; $index -lt $nodes.Count; $index++) {
    foreach ($property in @('id', 'title', 'path', 'prerequisites')) {
        if (-not (Test-ObjectProperty -Object $nodes[$index] -Name $property)) {
            Add-Error ('nodes[{0}]に必須プロパティがありません: {1}' -f $index, $property)
        }
    }
    foreach ($property in @('id', 'title', 'path')) {
        if ((Test-ObjectProperty -Object $nodes[$index] -Name $property) -and (-not ($nodes[$index].$property -is [string]) -or [string]::IsNullOrWhiteSpace([string]$nodes[$index].$property))) {
            Add-Error ('nodes[{0}].{1}は空でない文字列でなければなりません。' -f $index, $property)
        }
    }
    if ((Test-ObjectProperty -Object $nodes[$index] -Name 'prerequisites') -and -not ($nodes[$index].prerequisites -is [System.Array])) {
        Add-Error ('nodes[{0}].prerequisitesはJSON配列でなければなりません。' -f $index)
    }
}
Stop-IfErrors

$nodeById = @{}
$pathOwner = @{}
$adjacency = @{}
$reverse = @{}

foreach ($node in $nodes) {
    $id = [string]$node.id
    $path = ([string]$node.path).Replace('\', '/')

    if ([string]::IsNullOrWhiteSpace($id)) {
        Add-Error '空の章IDがあります。'
        continue
    }
    if ($nodeById.ContainsKey($id)) {
        Add-Error ('章IDが重複しています: {0}' -f $id)
        continue
    }
    if ([string]::IsNullOrWhiteSpace($path)) {
        Add-Error ('章{0}のpathが空です。' -f $id)
        continue
    }
    if ($pathOwner.ContainsKey($path)) {
        Add-Error ('章ファイルが複数IDで使われています: {0} ({1}, {2})' -f $path, $pathOwner[$path], $id)
        continue
    }

    $nodeById[$id] = $node
    $pathOwner[$path] = $id
    $adjacency[$id] = New-Object System.Collections.ArrayList
    $reverse[$id] = New-Object System.Collections.ArrayList

    try {
        $fullPath = [System.IO.Path]::GetFullPath((Join-Path $root ($path.Replace('/', [System.IO.Path]::DirectorySeparatorChar))))
    }
    catch {
        Add-Error ('章{0}のpathを解決できません: {1}' -f $id, $path)
        continue
    }
    $canonicalPath = Get-RepositoryPath -FullName $fullPath
    if ($null -eq $canonicalPath -or $canonicalPath -ne $path) {
        Add-Error ('章{0}のpathはリポジトリ内の正規相対パスではありません: {1}' -f $id, $path)
        continue
    }
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        Add-Error ('章{0}のファイルがありません: {1}' -f $id, $path)
    }
}

$entryId = [string]$manifest.entryId
$frontierId = [string]$manifest.frontierId
if (-not $nodeById.ContainsKey($entryId)) {
    Add-Error ('入口IDが存在しません: {0}' -f $entryId)
}
if (-not $nodeById.ContainsKey($frontierId)) {
    Add-Error ('研究前線IDが存在しません: {0}' -f $frontierId)
}

$navigationPath = ([string]$manifest.navigationPath).Replace('\', '/')
try {
    $navigationFullPath = [System.IO.Path]::GetFullPath((Join-Path $root ($navigationPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar))))
    $canonicalNavigationPath = Get-RepositoryPath -FullName $navigationFullPath
    if ($null -eq $canonicalNavigationPath -or $canonicalNavigationPath -ne $navigationPath) {
        Add-Error ('navigationPathはリポジトリ内の正規相対パスではありません: {0}' -f $navigationPath)
    }
    elseif (-not (Test-Path -LiteralPath $navigationFullPath -PathType Leaf)) {
        Add-Error ('概念地図ファイルがありません: {0}' -f $navigationPath)
    }
}
catch {
    Add-Error ('navigationPathを解決できません: {0}' -f $navigationPath)
}

foreach ($node in $nodes) {
    $id = [string]$node.id
    if (-not $nodeById.ContainsKey($id)) {
        continue
    }
    $seenPrerequisites = @{}
    foreach ($rawPrerequisite in @($node.prerequisites)) {
        $prerequisite = [string]$rawPrerequisite
        if ($seenPrerequisites.ContainsKey($prerequisite)) {
            Add-Error ('章{0}の前提が重複しています: {1}' -f $id, $prerequisite)
            continue
        }
        $seenPrerequisites[$prerequisite] = $true
        if ($prerequisite -eq $id) {
            Add-Error ('章{0}が自分自身に依存しています。' -f $id)
            continue
        }
        if (-not $nodeById.ContainsKey($prerequisite)) {
            Add-Error ('章{0}の前提IDが存在しません: {1}' -f $id, $prerequisite)
            continue
        }
        [void]$adjacency[$prerequisite].Add($id)
        [void]$reverse[$id].Add($prerequisite)
    }
}

$positionById = @{}
for ($index = 0; $index -lt $nodes.Count; $index++) {
    $positionById[[string]$nodes[$index].id] = $index
}
foreach ($node in $nodes) {
    $id = [string]$node.id
    foreach ($rawPrerequisite in @($node.prerequisites)) {
        $prerequisite = [string]$rawPrerequisite
        if ($positionById.ContainsKey($prerequisite) -and $positionById[$prerequisite] -ge $positionById[$id]) {
            Add-Error ('JSONの章順が前提順ではありません: {0} は {1} より前に必要です。' -f $prerequisite, $id)
        }
    }
}

if (Test-Path -LiteralPath $navigationFullPath -PathType Leaf) {
    $tableRows = @{}
    $navigationLines = Get-Content -LiteralPath $navigationFullPath -Encoding UTF8
    $rowPattern = '^\|\s*(?<id>[0-9]{2}[A-Z]?)\s*\|\s*\[[^\]]+\]\((?<path>[^)]+\.md)\)\s*\|\s*(?<prerequisites>[^|]+)\|\s*[^|]+\|\s*(?<next>[^|]+)\|'
    foreach ($line in $navigationLines) {
        $rowMatch = [regex]::Match($line, $rowPattern)
        if (-not $rowMatch.Success) {
            continue
        }
        $id = $rowMatch.Groups['id'].Value
        if ($tableRows.ContainsKey($id)) {
            Add-Error ('概念地図の章別台帳にIDが重複しています: {0}' -f $id)
            continue
        }
        $tableRows[$id] = $rowMatch
    }

    foreach ($node in $nodes) {
        $id = [string]$node.id
        if (-not $tableRows.ContainsKey($id)) {
            Add-Error ('概念地図の章別台帳に章がありません: {0}' -f $id)
            continue
        }
        $row = $tableRows[$id]
        $tablePath = 'book/' + $row.Groups['path'].Value.Replace('\', '/')
        $expectedPath = ([string]$node.path).Replace('\', '/')
        if ($tablePath -ne $expectedPath) {
            Add-Error ('概念地図の章{0}のpathがJSONと一致しません: expected={1}, actual={2}' -f $id, $expectedPath, $tablePath)
        }

        $actualPrerequisites = @([regex]::Matches($row.Groups['prerequisites'].Value, '(?<![0-9A-Z])[0-9]{2}[A-Z]?(?![0-9A-Z])') | ForEach-Object { $_.Value } | Sort-Object -Unique)
        $expectedPrerequisites = @($node.prerequisites | ForEach-Object { [string]$_ } | Sort-Object -Unique)
        if (($actualPrerequisites -join ',') -ne ($expectedPrerequisites -join ',')) {
            Add-Error ('概念地図の章{0}の前提がJSONと一致しません: expected={1}, actual={2}' -f $id, ($expectedPrerequisites -join ','), ($actualPrerequisites -join ','))
        }

        $actualNext = @([regex]::Matches($row.Groups['next'].Value, '(?<![0-9A-Z])[0-9]{2}[A-Z]?(?![0-9A-Z])') | ForEach-Object { $_.Value } | Sort-Object -Unique)
        $expectedNext = @($adjacency[$id] | ForEach-Object { [string]$_ } | Sort-Object -Unique)
        if (($actualNext -join ',') -ne ($expectedNext -join ',')) {
            Add-Error ('概念地図の章{0}の接続先がJSONと一致しません: expected={1}, actual={2}' -f $id, ($expectedNext -join ','), ($actualNext -join ','))
        }
    }

    foreach ($id in $tableRows.Keys) {
        if (-not $nodeById.ContainsKey($id)) {
            Add-Error ('概念地図の章別台帳にJSON未登録の章があります: {0}' -f $id)
        }
    }
}

$inDegree = @{}
$zeroQueue = New-Object System.Collections.Queue
foreach ($id in @($nodeById.Keys | Sort-Object)) {
    $inDegree[$id] = $reverse[$id].Count
    if ($inDegree[$id] -eq 0) {
        $zeroQueue.Enqueue($id)
    }
}

$processedCount = 0
while ($zeroQueue.Count -gt 0) {
    $current = [string]$zeroQueue.Dequeue()
    $processedCount++
    foreach ($next in @($adjacency[$current])) {
        $inDegree[$next]--
        if ($inDegree[$next] -eq 0) {
            $zeroQueue.Enqueue($next)
        }
    }
}

if ($processedCount -ne $nodeById.Count) {
    $cycleCandidates = @($inDegree.Keys | Where-Object { $inDegree[$_] -gt 0 } | Sort-Object)
    Add-Error ('依存関係に循環があります。循環に含まれる候補: {0}' -f ($cycleCandidates -join ', '))
}

function Get-ReachableIds {
    param(
        [Parameter(Mandatory = $true)][string]$Start,
        [Parameter(Mandatory = $true)][hashtable]$Graph
    )

    $seen = @{}
    if (-not $Graph.ContainsKey($Start)) {
        return $seen
    }
    $queue = New-Object System.Collections.Queue
    $queue.Enqueue($Start)
    $seen[$Start] = $true
    while ($queue.Count -gt 0) {
        $current = [string]$queue.Dequeue()
        foreach ($next in @($Graph[$current])) {
            if (-not $seen.ContainsKey($next)) {
                $seen[$next] = $true
                $queue.Enqueue($next)
            }
        }
    }
    return $seen
}

if ($nodeById.ContainsKey($entryId)) {
    $fromEntry = Get-ReachableIds -Start $entryId -Graph $adjacency
    foreach ($id in @($nodeById.Keys | Sort-Object)) {
        if (-not $fromEntry.ContainsKey($id)) {
            Add-Error ('入口{0}から到達できない孤立章があります: {1}' -f $entryId, $id)
        }
    }
}

if ($nodeById.ContainsKey($frontierId)) {
    $toFrontier = Get-ReachableIds -Start $frontierId -Graph $reverse
    foreach ($id in @($nodeById.Keys | Sort-Object)) {
        if (-not $toFrontier.ContainsKey($id)) {
            Add-Error ('研究前線{0}へ接続しない章があります: {1}' -f $frontierId, $id)
        }
    }
}

if (-not (Test-Path -LiteralPath $summaryPath -PathType Leaf)) {
    Add-Error 'book/SUMMARY.md がありません。'
}
else {
    $summaryText = Get-Content -LiteralPath $summaryPath -Raw -Encoding UTF8
    $summaryDirectory = Split-Path -Parent $summaryPath
    $orderedNodePaths = New-Object System.Collections.ArrayList
    $foundNavigationLink = $false
    foreach ($match in [regex]::Matches($summaryText, '\[[^\]]+\]\((?<target>[^)#?]+\.md)\)')) {
        $rawTarget = $match.Groups['target'].Value
        $absoluteUri = $null
        if ([uri]::TryCreate($rawTarget, [System.UriKind]::Absolute, [ref]$absoluteUri) -and $absoluteUri.Scheme -in @('http', 'https', 'mailto')) {
            continue
        }
        try {
            $target = [uri]::UnescapeDataString($rawTarget)
            if ([System.IO.Path]::IsPathRooted($target)) {
                Add-Error ('目次に絶対パスの章リンクがあります: {0}' -f $rawTarget)
                continue
            }
            $resolved = [System.IO.Path]::GetFullPath((Join-Path $summaryDirectory $target))
        }
        catch {
            Add-Error ('目次の章リンクを解決できません: {0}' -f $rawTarget)
            continue
        }
        $relative = Get-RepositoryPath -FullName $resolved
        if ($null -eq $relative) {
            Add-Error ('目次の章リンクがリポジトリ外を指しています: {0}' -f $rawTarget)
            continue
        }
        if ($pathOwner.ContainsKey($relative)) {
            [void]$orderedNodePaths.Add($relative)
        }
        if ($relative -eq $navigationPath) {
            $foundNavigationLink = $true
        }
    }

    $expectedPaths = @($nodes | ForEach-Object { ([string]$_.path).Replace('\', '/') })
    if ($orderedNodePaths.Count -ne $expectedPaths.Count) {
        Add-Error ('目次中の依存管理対象章は{0}件ですが、JSONには{1}件あります。' -f $orderedNodePaths.Count, $expectedPaths.Count)
    }
    else {
        for ($index = 0; $index -lt $expectedPaths.Count; $index++) {
            if ($orderedNodePaths[$index] -ne $expectedPaths[$index]) {
                Add-Error ('目次順が依存順と一致しません。位置{0}: expected={1}, actual={2}' -f ($index + 1), $expectedPaths[$index], $orderedNodePaths[$index])
                break
            }
        }
    }

    if (-not $foundNavigationLink) {
        Add-Error ('目次から概念地図へリンクされていません: {0}' -f $navigationPath)
    }
}

foreach ($message in $errors) {
    Write-Host ('[ERROR] {0}' -f $message)
}

if ($errors.Count -gt 0) {
    Write-Host ('依存関係検証に失敗しました: error={0}' -f $errors.Count)
    exit 1
}

$edgeCount = 0
foreach ($id in $adjacency.Keys) {
    $edgeCount += $adjacency[$id].Count
}
Write-Host ('依存関係検証に成功しました: nodes={0}, edges={1}, entry={2}, frontier={3}' -f $nodes.Count, $edgeCount, $entryId, $frontierId)
exit 0
