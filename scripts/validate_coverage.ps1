[CmdletBinding()]
param(
    [switch]$PrintGeneratedBlock,
    [switch]$WriteLedger
)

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
$coveragePath = Join-Path $root 'metadata\coverage.json'
$dependencyPath = Join-Path $root 'metadata\dependencies.json'
$backlogPath = Join-Path $root 'BACKLOG.md'
$sourcesPath = Join-Path $root 'SOURCES.md'
$ledgerPath = Join-Path $root 'COVERAGE.md'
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

# MSC2020の2桁分類データはMRとzbMATHの共同成果をCC BY-NC-SA 4.0に従って検証用へ変換した。
$expectedMscCodes = @(
    '00', '01', '03', '05', '06', '08', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '22',
    '26', '28', '30', '31', '32', '33', '34', '35', '37', '39', '40', '41', '42', '43', '44', '45', '46',
    '47', '49', '51', '52', '53', '54', '55', '57', '58', '60', '62', '65', '68', '70', '74', '76', '78',
    '80', '81', '82', '83', '85', '86', '90', '91', '92', '93', '94', '97'
)

# 教育領域データは文部科学省資料を政府標準利用規約2.0互換条件に従って検証用へ再構成した。
$expectedEducation = @(
    [pscustomobject]@{ Id = 'ES-A';     Stage = 'elementary';       Label = '数と計算' },
    [pscustomobject]@{ Id = 'ES-B';     Stage = 'elementary';       Label = '図形' },
    [pscustomobject]@{ Id = 'ES-C-M';   Stage = 'elementary';       Label = '測定（下学年）' },
    [pscustomobject]@{ Id = 'ES-C-R';   Stage = 'elementary';       Label = '変化と関係（上学年）' },
    [pscustomobject]@{ Id = 'ES-D';     Stage = 'elementary';       Label = 'データの活用' },
    [pscustomobject]@{ Id = 'JHS-A';    Stage = 'lower-secondary';  Label = '数と式' },
    [pscustomobject]@{ Id = 'JHS-B';    Stage = 'lower-secondary';  Label = '図形' },
    [pscustomobject]@{ Id = 'JHS-C';    Stage = 'lower-secondary';  Label = '関数' },
    [pscustomobject]@{ Id = 'JHS-D';    Stage = 'lower-secondary';  Label = 'データの活用' },
    [pscustomobject]@{ Id = 'SHS-I-1';  Stage = 'upper-secondary';  Label = '数と式' },
    [pscustomobject]@{ Id = 'SHS-I-2';  Stage = 'upper-secondary';  Label = '図形と計量' },
    [pscustomobject]@{ Id = 'SHS-I-3';  Stage = 'upper-secondary';  Label = '二次関数' },
    [pscustomobject]@{ Id = 'SHS-I-4';  Stage = 'upper-secondary';  Label = 'データの分析' },
    [pscustomobject]@{ Id = 'SHS-II-1'; Stage = 'upper-secondary';  Label = 'いろいろな式' },
    [pscustomobject]@{ Id = 'SHS-II-2'; Stage = 'upper-secondary';  Label = '図形と方程式' },
    [pscustomobject]@{ Id = 'SHS-II-3'; Stage = 'upper-secondary';  Label = '指数関数・対数関数' },
    [pscustomobject]@{ Id = 'SHS-II-4'; Stage = 'upper-secondary';  Label = '三角関数' },
    [pscustomobject]@{ Id = 'SHS-II-5'; Stage = 'upper-secondary';  Label = '微分・積分の考え' },
    [pscustomobject]@{ Id = 'SHS-III-1'; Stage = 'upper-secondary'; Label = '極限' },
    [pscustomobject]@{ Id = 'SHS-III-2'; Stage = 'upper-secondary'; Label = '微分法' },
    [pscustomobject]@{ Id = 'SHS-III-3'; Stage = 'upper-secondary'; Label = '積分法' },
    [pscustomobject]@{ Id = 'SHS-A-1';  Stage = 'upper-secondary';  Label = '図形の性質' },
    [pscustomobject]@{ Id = 'SHS-A-2';  Stage = 'upper-secondary';  Label = '場合の数と確率' },
    [pscustomobject]@{ Id = 'SHS-A-3';  Stage = 'upper-secondary';  Label = '数学と人間の活動' },
    [pscustomobject]@{ Id = 'SHS-B-1';  Stage = 'upper-secondary';  Label = '数列' },
    [pscustomobject]@{ Id = 'SHS-B-2';  Stage = 'upper-secondary';  Label = '統計的な推測' },
    [pscustomobject]@{ Id = 'SHS-B-3';  Stage = 'upper-secondary';  Label = '数学と社会生活' },
    [pscustomobject]@{ Id = 'SHS-C-1';  Stage = 'upper-secondary';  Label = 'ベクトル' },
    [pscustomobject]@{ Id = 'SHS-C-2';  Stage = 'upper-secondary';  Label = '平面上の曲線と複素数平面' },
    [pscustomobject]@{ Id = 'SHS-C-3';  Stage = 'upper-secondary';  Label = '数学的な表現の工夫' }
)

$maturityLevels = @('unstarted', 'overview', 'learnable')
$maturityLabels = @{
    'unstarted' = '未着手'
    'overview' = '概説'
    'learnable' = '学習可能'
}
$stageLabels = @{
    'elementary' = '小学校'
    'lower-secondary' = '中学校'
    'upper-secondary' = '高等学校'
}

if ($PrintGeneratedBlock -and $WriteLedger) {
    Write-Host '[ERROR] -PrintGeneratedBlockと-WriteLedgerは同時に指定できません。'
    exit 1
}

function Add-Error {
    param([Parameter(Mandatory = $true)][string]$Message)
    [void]$errors.Add($Message)
}

function Stop-IfErrors {
    if ($errors.Count -gt 0) {
        foreach ($message in $errors) {
            Write-Host ('[ERROR] {0}' -f $message)
        }
        Write-Host ('カバレッジ検証に失敗しました: error={0}' -f $errors.Count)
        exit 1
    }
}

function Read-StrictUtf8Text {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$DisplayPath
    )

    try {
        return [System.IO.File]::ReadAllText($Path, $strictUtf8)
    }
    catch {
        Add-Error ('{0}をUTF-8として読み込めません: {1}' -f $DisplayPath, $_.Exception.Message)
        return $null
    }
}

function Test-ObjectProperty {
    param(
        [Parameter(Mandatory = $true)][AllowNull()]$Object,
        [Parameter(Mandatory = $true)][string]$Name
    )
    return @($Object.PSObject.Properties.Name) -ccontains $Name
}

function Test-ObjectShape {
    param(
        [Parameter(Mandatory = $true)][AllowNull()]$Object,
        [Parameter(Mandatory = $true)][string]$Context,
        [Parameter(Mandatory = $true)][string[]]$Required,
        [string[]]$Optional = @()
    )

    if ($null -eq $Object -or -not ($Object -is [System.Management.Automation.PSCustomObject])) {
        Add-Error ('{0}はJSONオブジェクトでなければなりません。' -f $Context)
        return $false
    }

    $valid = $true
    $names = @($Object.PSObject.Properties.Name)
    $allowed = @($Required + $Optional)
    foreach ($name in $Required) {
        if (-not ($names -ccontains $name)) {
            Add-Error ('{0}に必須プロパティがありません: {1}' -f $Context, $name)
            $valid = $false
        }
    }
    foreach ($name in $names) {
        if (-not ($allowed -ccontains $name)) {
            Add-Error ('{0}に未対応のプロパティがあります: {1}' -f $Context, $name)
            $valid = $false
        }
    }
    return $valid
}

function Test-JsonDuplicatePropertyNames {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$DisplayPath
    )

    # Windows PowerShell 5.1のConvertFrom-Jsonは同名キーを最後の値で上書きする。
    # 解析前に文字列とobject scopeを追跡し、同一オブジェクト内の重複キーを拒否する。
    $frames = New-Object System.Collections.ArrayList
    $length = $Text.Length
    for ($index = 0; $index -lt $length; $index++) {
        $character = $Text[$index]
        if ($character -eq '"') {
            $start = $index
            $index++
            while ($index -lt $length) {
                if ($Text[$index] -eq '\') {
                    $index += 2
                    continue
                }
                if ($Text[$index] -eq '"') {
                    break
                }
                $index++
            }
            if ($index -ge $length) {
                return
            }

            $lookAhead = $index + 1
            while ($lookAhead -lt $length -and [char]::IsWhiteSpace($Text[$lookAhead])) {
                $lookAhead++
            }
            if ($lookAhead -lt $length -and $Text[$lookAhead] -eq ':' -and $frames.Count -gt 0) {
                $frame = $frames[$frames.Count - 1]
                if ($frame.Type -eq 'object') {
                    $token = $Text.Substring($start, $index - $start + 1)
                    try {
                        $name = [string]($token | ConvertFrom-Json)
                        if (-not $frame.Keys.Add($name)) {
                            Add-Error ('{0}のJSONオブジェクトに同名プロパティが重複しています: {1}' -f $DisplayPath, $name)
                        }
                    }
                    catch {
                        # JSON構文そのもののエラーは後段のConvertFrom-Jsonで報告する。
                    }
                }
            }
            continue
        }
        if ($character -eq '{') {
            $keys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
            [void]$frames.Add([pscustomobject]@{ Type = 'object'; Keys = $keys })
            continue
        }
        if ($character -eq '[') {
            [void]$frames.Add([pscustomobject]@{ Type = 'array'; Keys = $null })
            continue
        }
        if (($character -eq '}' -or $character -eq ']') -and $frames.Count -gt 0) {
            $frames.RemoveAt($frames.Count - 1)
        }
    }
}

function ConvertFrom-StrictJson {
    param(
        [Parameter(Mandatory = $true)][string]$Text,
        [Parameter(Mandatory = $true)][string]$DisplayPath
    )

    Test-JsonDuplicatePropertyNames -Text $Text -DisplayPath $DisplayPath
    try {
        return ($Text | ConvertFrom-Json)
    }
    catch {
        Add-Error ('{0}をJSONとして解析できません: {1}' -f $DisplayPath, $_.Exception.Message)
        return $null
    }
}

function Get-RepositoryPath {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $full = [System.IO.Path]::GetFullPath($FullName)
    if (-not $full.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }
    return $full.Substring($rootPrefix.Length).Replace('\', '/')
}

try {
    $tokyoTimeZone = [System.TimeZoneInfo]::FindSystemTimeZoneById('Tokyo Standard Time')
    $todayInTokyo = [System.TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $tokyoTimeZone).Date
}
catch {
    # Windows PowerShell 5.1はWindows上で動くが、タイムゾーン取得不能時もJSTはDSTを持たない。
    $todayInTokyo = [datetime]::UtcNow.AddHours(9).Date
}

function Test-IsoDate {
    param(
        $Value,
        [Parameter(Mandatory = $true)][string]$Context
    )

    if (-not ($Value -is [string])) {
        Add-Error ('{0}は文字列のISO日付でなければなりません。' -f $Context)
        return $false
    }
    $parsed = [datetime]::MinValue
    $valid = [datetime]::TryParseExact(
        $Value,
        'yyyy-MM-dd',
        [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Globalization.DateTimeStyles]::None,
        [ref]$parsed
    )
    if (-not $valid -or $parsed.ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture) -cne $Value) {
        Add-Error ('{0}は実在するyyyy-MM-dd日付でなければなりません: {1}' -f $Context, $Value)
        return $false
    }
    if ($parsed.Date -gt $todayInTokyo) {
        Add-Error ('{0}が日本時間の未来日です: {1}' -f $Context, $Value)
        return $false
    }
    return $true
}

function Test-Label {
    param(
        $Value,
        [Parameter(Mandatory = $true)][string]$Context
    )

    if (-not ($Value -is [string]) -or [string]::IsNullOrWhiteSpace([string]$Value)) {
        Add-Error ('{0}は空でない文字列でなければなりません。' -f $Context)
        return $false
    }
    if ($Value.IndexOf([char]10) -ge 0 -or $Value.IndexOf([char]13) -ge 0 -or $Value.Contains('|')) {
        Add-Error ('{0}には改行または表区切り文字を使用できません。' -f $Context)
        return $false
    }
    return $true
}

function Normalize-Newlines {
    param([Parameter(Mandatory = $true)][string]$Text)
    $crlf = [string][char]13 + [string][char]10
    return $Text.Replace($crlf, [string][char]10).Replace([string][char]13, [string][char]10)
}

function Format-ChapterPaths {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Array]$Paths)
    if ($Paths.Count -eq 0) {
        return '—'
    }
    $items = New-Object System.Collections.ArrayList
    foreach ($path in $Paths) {
        [void]$items.Add(('[{0}]({0})' -f $path))
    }
    return ($items -join '<br>')
}

function Format-BacklogIds {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Array]$Ids)
    if ($Ids.Count -eq 0) {
        return '—'
    }
    $items = New-Object System.Collections.ArrayList
    foreach ($id in $Ids) {
        [void]$items.Add(('[{0}](BACKLOG.md)' -f $id))
    }
    return ($items -join '<br>')
}

foreach ($requiredFile in @(
    [pscustomobject]@{ Path = $coveragePath; Display = 'metadata/coverage.json' },
    [pscustomobject]@{ Path = $dependencyPath; Display = 'metadata/dependencies.json' },
    [pscustomobject]@{ Path = $backlogPath; Display = 'BACKLOG.md' },
    [pscustomobject]@{ Path = $sourcesPath; Display = 'SOURCES.md' }
)) {
    if (-not (Test-Path -LiteralPath $requiredFile.Path -PathType Leaf)) {
        Add-Error ('{0}がありません。' -f $requiredFile.Display)
    }
}
Stop-IfErrors

$coverageText = Read-StrictUtf8Text -Path $coveragePath -DisplayPath 'metadata/coverage.json'
$dependencyText = Read-StrictUtf8Text -Path $dependencyPath -DisplayPath 'metadata/dependencies.json'
$backlogText = Read-StrictUtf8Text -Path $backlogPath -DisplayPath 'BACKLOG.md'
$sourcesText = Read-StrictUtf8Text -Path $sourcesPath -DisplayPath 'SOURCES.md'
Stop-IfErrors

$coverage = ConvertFrom-StrictJson -Text $coverageText -DisplayPath 'metadata/coverage.json'
$dependencies = ConvertFrom-StrictJson -Text $dependencyText -DisplayPath 'metadata/dependencies.json'
Stop-IfErrors

$rootRequired = @('schemaVersion', 'ledgerPath', 'lastChecked', 'maturityLevels', 'standards', 'mscCoverage', 'educationCoverage')
if (-not (Test-ObjectShape -Object $coverage -Context 'coverage.jsonのルート' -Required $rootRequired)) {
    Stop-IfErrors
}
if (-not (Test-JsonInteger $coverage.schemaVersion) -or $coverage.schemaVersion -ne 2) {
    Add-Error ('schemaVersionは整数2でなければなりません: {0}' -f $coverage.schemaVersion)
}
if (-not ($coverage.ledgerPath -is [string]) -or $coverage.ledgerPath -cne 'COVERAGE.md') {
    Add-Error 'ledgerPathはCOVERAGE.mdでなければなりません。'
}
[void](Test-IsoDate -Value $coverage.lastChecked -Context 'coverage.jsonのルート.lastChecked')
if (-not ($coverage.maturityLevels -is [System.Array])) {
    Add-Error 'maturityLevelsはJSON配列でなければなりません。'
}
elseif ($coverage.maturityLevels.Count -ne $maturityLevels.Count) {
    Add-Error ('maturityLevelsは定義済みの3値でなければなりません: actual={0}' -f $coverage.maturityLevels.Count)
}
else {
    for ($index = 0; $index -lt $maturityLevels.Count; $index++) {
        if (-not ($coverage.maturityLevels[$index] -is [string]) -or $coverage.maturityLevels[$index] -cne $maturityLevels[$index]) {
            Add-Error ('maturityLevelsの位置{0}が不正です: expected={1}, actual={2}' -f ($index + 1), $maturityLevels[$index], $coverage.maturityLevels[$index])
        }
    }
}
if (-not ($coverage.mscCoverage -is [System.Array])) {
    Add-Error 'mscCoverageはJSON配列でなければなりません。'
}
if (-not ($coverage.educationCoverage -is [System.Array])) {
    Add-Error 'educationCoverageはJSON配列でなければなりません。'
}

$standardRequired = @('mscEdition', 'mscSourceId', 'educationFramework', 'educationSourceIds', 'rights')
if (Test-ObjectShape -Object $coverage.standards -Context 'standards' -Required $standardRequired) {
    if (-not ($coverage.standards.mscEdition -is [string]) -or $coverage.standards.mscEdition -cne 'MSC2020') {
        Add-Error 'standards.mscEditionはMSC2020でなければなりません。'
    }
    if (-not ($coverage.standards.mscSourceId -is [string]) -or $coverage.standards.mscSourceId -cne 'SRC-MSC-2020') {
        Add-Error 'standards.mscSourceIdはSRC-MSC-2020でなければなりません。'
    }
    if (-not ($coverage.standards.educationFramework -is [string]) -or $coverage.standards.educationFramework -cne 'MEXT-H29-H30') {
        Add-Error 'standards.educationFrameworkはMEXT-H29-H30でなければなりません。'
    }
    $expectedSourceIds = @(
        'SRC-MEXT-2017-ELEMENTARY-MATH',
        'SRC-MEXT-2017-JUNIOR-MATH',
        'SRC-MEXT-2018-HIGH-MATH'
    )
    if (-not ($coverage.standards.educationSourceIds -is [System.Array])) {
        Add-Error 'standards.educationSourceIdsはJSON配列でなければなりません。'
    }
    elseif ($coverage.standards.educationSourceIds.Count -ne $expectedSourceIds.Count) {
        Add-Error ('standards.educationSourceIdsは指定された3件でなければなりません: actual={0}' -f $coverage.standards.educationSourceIds.Count)
    }
    else {
        for ($index = 0; $index -lt $expectedSourceIds.Count; $index++) {
            if (-not ($coverage.standards.educationSourceIds[$index] -is [string]) -or $coverage.standards.educationSourceIds[$index] -cne $expectedSourceIds[$index]) {
                Add-Error ('standards.educationSourceIdsの位置{0}が不正です: expected={1}, actual={2}' -f ($index + 1), $expectedSourceIds[$index], $coverage.standards.educationSourceIds[$index])
            }
        }
    }
    if (Test-ObjectShape -Object $coverage.standards.rights -Context 'standards.rights' -Required @('msc', 'education')) {
        if (Test-ObjectShape -Object $coverage.standards.rights.msc -Context 'standards.rights.msc' -Required @('licenseId', 'attribution', 'modifications')) {
            if ($coverage.standards.rights.msc.licenseId -cne 'CC-BY-NC-SA-4.0') {
                Add-Error 'standards.rights.msc.licenseIdが不正です。'
            }
            foreach ($name in @('attribution', 'modifications')) {
                if (-not ($coverage.standards.rights.msc.$name -is [string]) -or [string]::IsNullOrWhiteSpace($coverage.standards.rights.msc.$name)) {
                    Add-Error ('standards.rights.msc.{0}は空でない文字列でなければなりません。' -f $name)
                }
            }
        }
        if (Test-ObjectShape -Object $coverage.standards.rights.education -Context 'standards.rights.education' -Required @('licenseId', 'attribution', 'modifications')) {
            if ($coverage.standards.rights.education.licenseId -cne 'GOV-JP-TERMS-2.0-CC-BY-4.0-COMPATIBLE') {
                Add-Error 'standards.rights.education.licenseIdが不正です。'
            }
            foreach ($name in @('attribution', 'modifications')) {
                if (-not ($coverage.standards.rights.education.$name -is [string]) -or [string]::IsNullOrWhiteSpace($coverage.standards.rights.education.$name)) {
                    Add-Error ('standards.rights.education.{0}は空でない文字列でなければなりません。' -f $name)
                }
            }
        }
    }
}
Stop-IfErrors

$sourceIdSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
foreach ($match in [regex]::Matches($sourcesText, '(?m)^#### (?<id>SRC-[A-Z0-9]+(?:[.-][A-Z0-9]+)*)[ \t]*$')) {
    $sourceId = $match.Groups['id'].Value
    if (-not $sourceIdSet.Add($sourceId)) {
        Add-Error ('SOURCES.mdに出典IDが重複しています: {0}' -f $sourceId)
    }
}
foreach ($sourceId in @(
    'SRC-MSC-2020',
    'SRC-MEXT-2017-ELEMENTARY-MATH',
    'SRC-MEXT-2017-JUNIOR-MATH',
    'SRC-MEXT-2018-HIGH-MATH'
)) {
    if (-not $sourceIdSet.Contains($sourceId)) {
        Add-Error ('coverage.jsonが参照する出典IDがSOURCES.mdにありません: {0}' -f $sourceId)
    }
}

$backlogIdSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$backlogPattern = '^- \[(?: |x)\] \[P[0-3]\]\[R\d{3}\]\[(?<id>[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*-\d{3})\][ \t]'
$insideFence = $false
foreach ($line in (Normalize-Newlines -Text $backlogText).Split([char]10)) {
    if ($line -match '^[ \t]*```') {
        $insideFence = -not $insideFence
        continue
    }
    if (-not $insideFence) {
        $match = [regex]::Match($line, $backlogPattern)
        if ($match.Success) {
            $backlogId = $match.Groups['id'].Value
            if (-not $backlogIdSet.Add($backlogId)) {
                Add-Error ('BACKLOG.mdにタスクIDが重複しています: {0}' -f $backlogId)
            }
        }
    }
}
if ($backlogIdSet.Count -eq 0) {
    Add-Error 'BACKLOG.mdから機械可読なタスクIDを一件も取得できません。'
}

$dependencyPathSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
if (-not (Test-ObjectProperty -Object $dependencies -Name 'nodes') -or -not ($dependencies.nodes -is [System.Array])) {
    Add-Error 'metadata/dependencies.jsonのnodesはJSON配列でなければなりません。'
}
else {
    foreach ($node in $dependencies.nodes) {
        if ($null -eq $node -or -not (Test-ObjectProperty -Object $node -Name 'path') -or -not ($node.path -is [string])) {
            Add-Error 'metadata/dependencies.jsonにpath文字列を持たない章があります。'
            continue
        }
        if (-not $dependencyPathSet.Add([string]$node.path)) {
            Add-Error ('metadata/dependencies.jsonに章パスが重複しています: {0}' -f $node.path)
        }
    }
}
Stop-IfErrors

$allChapterPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)

function Test-CommonCoverageRecord {
    param(
        [Parameter(Mandatory = $true)]$Record,
        [Parameter(Mandatory = $true)][string]$Context
    )

    [void](Test-Label -Value $Record.labelJa -Context ($Context + '.labelJa'))
    if (Test-ObjectProperty -Object $Record -Name 'gap') {
        [void](Test-Label -Value $Record.gap -Context ($Context + '.gap'))
    }

    $maturityIsValid = $Record.maturity -is [string] -and $maturityLevels -ccontains [string]$Record.maturity
    if (-not $maturityIsValid) {
        Add-Error ('{0}.maturityは定義済みenumでなければなりません: {1}' -f $Context, $Record.maturity)
    }

    [void](Test-IsoDate -Value $Record.lastChecked -Context ($Context + '.lastChecked'))
    if ($Record.lastChecked -is [string] -and $coverage.lastChecked -is [string] -and $Record.lastChecked -cgt $coverage.lastChecked) {
        Add-Error ('{0}.lastCheckedがルートの最終確認日より後です: record={1}, root={2}' -f $Context, $Record.lastChecked, $coverage.lastChecked)
    }

    if (-not ($Record.researchCardIds -is [System.Array])) {
        Add-Error ('{0}.researchCardIdsはJSON配列でなければなりません。' -f $Context)
    }
    else {
        $recordResearchSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
        foreach ($rawCardId in $Record.researchCardIds) {
            if (-not ($rawCardId -is [string]) -or $rawCardId -cnotmatch '^RF-[0-9]{2}-[0-9]{3}$') {
                Add-Error ('{0}.researchCardIdsに不正なIDがあります: {1}' -f $Context, $rawCardId)
                continue
            }
            if (-not $recordResearchSet.Add([string]$rawCardId)) {
                Add-Error ('{0}.researchCardIdsにIDが重複しています: {1}' -f $Context, $rawCardId)
            }
        }
    }

    if (-not ($Record.chapterPaths -is [System.Array])) {
        Add-Error ('{0}.chapterPathsはJSON配列でなければなりません。' -f $Context)
    }
    else {
        if ($maturityIsValid) {
            if ($Record.maturity -ceq 'unstarted' -and $Record.chapterPaths.Count -ne 0) {
                Add-Error ('{0}はunstartedなのでchapterPathsを空にしなければなりません。' -f $Context)
            }
            if ($Record.maturity -cne 'unstarted' -and $Record.chapterPaths.Count -eq 0) {
                Add-Error ('{0}は{1}なのでchapterPathsが一件以上必要です。' -f $Context, $Record.maturity)
            }
        }

        $recordPathSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
        foreach ($rawPath in $Record.chapterPaths) {
            if (-not ($rawPath -is [string]) -or [string]::IsNullOrWhiteSpace([string]$rawPath)) {
                Add-Error ('{0}.chapterPathsには空でない文字列だけを使用できます。' -f $Context)
                continue
            }
            $path = [string]$rawPath
            if (-not $recordPathSet.Add($path)) {
                Add-Error ('{0}.chapterPathsに章パスが重複しています: {1}' -f $Context, $path)
                continue
            }
            if ([System.IO.Path]::IsPathRooted($path) -or $path.Contains('\') -or -not $path.StartsWith('book/', [System.StringComparison]::Ordinal) -or -not $path.EndsWith('.md', [System.StringComparison]::Ordinal)) {
                Add-Error ('{0}.chapterPathsはbook/から始まる相対Markdownパスでなければなりません: {1}' -f $Context, $path)
                continue
            }
            $segments = @($path.Split('/'))
            if (@($segments | Where-Object { $_ -eq '' -or $_ -eq '.' -or $_ -eq '..' }).Count -gt 0) {
                Add-Error ('{0}.chapterPathsは正規化済みパスでなければなりません: {1}' -f $Context, $path)
                continue
            }
            try {
                $fullPath = [System.IO.Path]::GetFullPath((Join-Path $root ($path.Replace('/', [System.IO.Path]::DirectorySeparatorChar))))
                $repositoryPath = Get-RepositoryPath -FullName $fullPath
            }
            catch {
                Add-Error ('{0}.chapterPathsを解決できません: {1} ({2})' -f $Context, $path, $_.Exception.Message)
                continue
            }
            if ($null -eq $repositoryPath -or $repositoryPath -cne $path) {
                Add-Error ('{0}.chapterPathsがリポジトリ内の正規パスではありません: {1}' -f $Context, $path)
                continue
            }
            if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
                Add-Error ('{0}.chapterPathsの章ファイルがありません: {1}' -f $Context, $path)
            }
            if (-not $dependencyPathSet.Contains($path)) {
                Add-Error ('{0}.chapterPathsがmetadata/dependencies.jsonに登録されていません: {1}' -f $Context, $path)
            }
            [void]$allChapterPaths.Add($path)
        }
    }

    if (-not ($Record.backlogIds -is [System.Array])) {
        Add-Error ('{0}.backlogIdsはJSON配列でなければなりません。' -f $Context)
    }
    else {
        if ($Record.backlogIds.Count -eq 0) {
            Add-Error ('{0}.backlogIdsには残作業を追跡するIDが一件以上必要です。' -f $Context)
        }
        $recordBacklogSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
        foreach ($rawId in $Record.backlogIds) {
            if (-not ($rawId -is [string]) -or $rawId -cnotmatch '^[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*-\d{3}$') {
                Add-Error ('{0}.backlogIdsに不正なIDがあります: {1}' -f $Context, $rawId)
                continue
            }
            $backlogId = [string]$rawId
            if (-not $recordBacklogSet.Add($backlogId)) {
                Add-Error ('{0}.backlogIdsにIDが重複しています: {1}' -f $Context, $backlogId)
                continue
            }
            if (-not $backlogIdSet.Contains($backlogId)) {
                Add-Error ('{0}.backlogIdsがBACKLOG.mdに存在しません: {1}' -f $Context, $backlogId)
            }
        }
    }
}

$mscRequired = @('code', 'labelJa', 'maturity', 'chapterPaths', 'backlogIds', 'lastChecked', 'researchCardIds')
$mscByCode = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$expectedMscSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
foreach ($code in $expectedMscCodes) {
    [void]$expectedMscSet.Add($code)
}

foreach ($record in $coverage.mscCoverage) {
    $identity = if ($null -ne $record -and (Test-ObjectProperty -Object $record -Name 'code')) { [string]$record.code } else { '?' }
    $context = 'mscCoverage[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $record -Context $context -Required $mscRequired -Optional @('gap'))) {
        continue
    }
    if (-not ($record.code -is [string]) -or $record.code -cnotmatch '^\d{2}$') {
        Add-Error ('{0}.codeは2桁の文字列でなければなりません: {1}' -f $context, $record.code)
    }
    else {
        $code = [string]$record.code
        if (-not $expectedMscSet.Contains($code)) {
            Add-Error ('MSC2020の未知の2桁分類があります: {0}' -f $code)
        }
        if ($mscByCode.ContainsKey($code)) {
            Add-Error ('mscCoverageにコードが重複しています: {0}' -f $code)
        }
        else {
            $mscByCode.Add($code, $record)
        }
    }
    Test-CommonCoverageRecord -Record $record -Context $context
}

if ($coverage.mscCoverage.Count -ne 63) {
    Add-Error ('mscCoverageは63件でなければなりません: actual={0}' -f $coverage.mscCoverage.Count)
}
foreach ($code in $expectedMscCodes) {
    if (-not $mscByCode.ContainsKey($code)) {
        Add-Error ('mscCoverageにMSC2020大分類がありません: {0}' -f $code)
    }
}
if ($coverage.mscCoverage.Count -eq $expectedMscCodes.Count) {
    for ($index = 0; $index -lt $expectedMscCodes.Count; $index++) {
        $actualCode = if ($coverage.mscCoverage[$index] -is [System.Management.Automation.PSCustomObject] -and (Test-ObjectProperty -Object $coverage.mscCoverage[$index] -Name 'code')) { [string]$coverage.mscCoverage[$index].code } else { '?' }
        if ($actualCode -cne $expectedMscCodes[$index]) {
            Add-Error ('mscCoverageの順序が不正です。位置{0}: expected={1}, actual={2}' -f ($index + 1), $expectedMscCodes[$index], $actualCode)
            break
        }
    }
}

$educationRequired = @('id', 'stage', 'labelJa', 'maturity', 'chapterPaths', 'backlogIds', 'lastChecked', 'researchCardIds')
$educationById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$expectedEducationById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
foreach ($expected in $expectedEducation) {
    $expectedEducationById.Add($expected.Id, $expected)
}

foreach ($record in $coverage.educationCoverage) {
    $identity = if ($null -ne $record -and (Test-ObjectProperty -Object $record -Name 'id')) { [string]$record.id } else { '?' }
    $context = 'educationCoverage[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $record -Context $context -Required $educationRequired -Optional @('gap'))) {
        continue
    }
    if (-not ($record.id -is [string]) -or [string]::IsNullOrWhiteSpace([string]$record.id)) {
        Add-Error ('{0}.idは空でない文字列でなければなりません。' -f $context)
    }
    else {
        $id = [string]$record.id
        if (-not $expectedEducationById.ContainsKey($id)) {
            Add-Error ('教育領域の未知のIDがあります: {0}' -f $id)
        }
        else {
            $expected = $expectedEducationById[$id]
            if (-not ($record.stage -is [string]) -or $record.stage -cne $expected.Stage) {
                Add-Error ('{0}.stageが不正です: expected={1}, actual={2}' -f $context, $expected.Stage, $record.stage)
            }
            if (-not ($record.labelJa -is [string]) -or $record.labelJa -cne $expected.Label) {
                Add-Error ('{0}.labelJaが教育課程の固定ラベルと一致しません: expected={1}, actual={2}' -f $context, $expected.Label, $record.labelJa)
            }
        }
        if ($educationById.ContainsKey($id)) {
            Add-Error ('educationCoverageにIDが重複しています: {0}' -f $id)
        }
        else {
            $educationById.Add($id, $record)
        }
    }
    Test-CommonCoverageRecord -Record $record -Context $context
}

if ($coverage.educationCoverage.Count -ne 30) {
    Add-Error ('educationCoverageは30件でなければなりません: actual={0}' -f $coverage.educationCoverage.Count)
}
foreach ($expected in $expectedEducation) {
    if (-not $educationById.ContainsKey($expected.Id)) {
        Add-Error ('educationCoverageに教育領域がありません: {0}' -f $expected.Id)
    }
}
if ($coverage.educationCoverage.Count -eq $expectedEducation.Count) {
    for ($index = 0; $index -lt $expectedEducation.Count; $index++) {
        $actualId = if ($coverage.educationCoverage[$index] -is [System.Management.Automation.PSCustomObject] -and (Test-ObjectProperty -Object $coverage.educationCoverage[$index] -Name 'id')) { [string]$coverage.educationCoverage[$index].id } else { '?' }
        if ($actualId -cne $expectedEducation[$index].Id) {
            Add-Error ('educationCoverageの順序が不正です。位置{0}: expected={1}, actual={2}' -f ($index + 1), $expectedEducation[$index].Id, $actualId)
            break
        }
    }
}
Stop-IfErrors

$mscCounts = @{}
$educationCounts = @{}
$mscResearchTargetCount = 0
$educationResearchTargetCount = 0
foreach ($level in $maturityLevels) {
    $mscCounts[$level] = 0
    $educationCounts[$level] = 0
}
foreach ($record in $coverage.mscCoverage) {
    $mscCounts[[string]$record.maturity]++
    if (@($record.researchCardIds).Count -gt 0) { $mscResearchTargetCount++ }
}
foreach ($record in $coverage.educationCoverage) {
    $educationCounts[[string]$record.maturity]++
    if (@($record.researchCardIds).Count -gt 0) { $educationResearchTargetCount++ }
}
$mscTotal = 0
$educationTotal = 0
foreach ($level in $maturityLevels) {
    $mscTotal += $mscCounts[$level]
    $educationTotal += $educationCounts[$level]
}
if ($mscTotal -ne 63) {
    Add-Error ('MSC成熟度集計が63件になりません: {0}' -f $mscTotal)
}
if ($educationTotal -ne 30) {
    Add-Error ('教育領域成熟度集計が30件になりません: {0}' -f $educationTotal)
}
Stop-IfErrors

$generatedLines = New-Object System.Collections.ArrayList
[void]$generatedLines.Add(('最終全体確認日: {0}' -f $coverage.lastChecked))
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## 集計')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| 軸 | 総数 | 未着手 | 概説 | 学習可能 | 研究更新対象 |')
[void]$generatedLines.Add('|---|---:|---:|---:|---:|---:|')
[void]$generatedLines.Add(('| MSC2020 | 63 | {0} | {1} | {2} | {3} |' -f $mscCounts['unstarted'], $mscCounts['overview'], $mscCounts['learnable'], $mscResearchTargetCount))
[void]$generatedLines.Add(('| 初等・中等教育 | 30 | {0} | {1} | {2} | {3} |' -f $educationCounts['unstarted'], $educationCounts['overview'], $educationCounts['learnable'], $educationResearchTargetCount))
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## MSC2020大分類（63分類）')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| MSC | 分野 | 成熟度 | 研究カード | 章 | バックログ | 不足・次の作業 | 最終確認日 |')
[void]$generatedLines.Add('|---|---|---|---|---|---|---|---|')
foreach ($record in $coverage.mscCoverage) {
    $chapters = Format-ChapterPaths -Paths $record.chapterPaths
    $backlogIds = Format-BacklogIds -Ids $record.backlogIds
    $gap = if (Test-ObjectProperty -Object $record -Name 'gap') { [string]$record.gap } else { '—' }
    $researchCards = if (@($record.researchCardIds).Count -eq 0) { '—' } else { @($record.researchCardIds) -join ', ' }
    [void]$generatedLines.Add(('| {0} | {1} | {2} | {3} | {4} | {5} | {6} | {7} |' -f $record.code, $record.labelJa, $maturityLabels[[string]$record.maturity], $researchCards, $chapters, $backlogIds, $gap, $record.lastChecked))
}
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## 初等・中等教育領域（30領域）')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| ID | 段階 | 領域 | 成熟度 | 研究カード | 章 | バックログ | 不足・次の作業 | 最終確認日 |')
[void]$generatedLines.Add('|---|---|---|---|---|---|---|---|---|')
foreach ($record in $coverage.educationCoverage) {
    $chapters = Format-ChapterPaths -Paths $record.chapterPaths
    $backlogIds = Format-BacklogIds -Ids $record.backlogIds
    $gap = if (Test-ObjectProperty -Object $record -Name 'gap') { [string]$record.gap } else { '—' }
    $researchCards = if (@($record.researchCardIds).Count -eq 0) { '—' } else { @($record.researchCardIds) -join ', ' }
    [void]$generatedLines.Add(('| {0} | {1} | {2} | {3} | {4} | {5} | {6} | {7} | {8} |' -f $record.id, $stageLabels[[string]$record.stage], $record.labelJa, $maturityLabels[[string]$record.maturity], $researchCards, $chapters, $backlogIds, $gap, $record.lastChecked))
}

$generatedBody = $generatedLines -join [string][char]10
$startMarker = '<!-- BEGIN GENERATED COVERAGE -->'
$endMarker = '<!-- END GENERATED COVERAGE -->'

if ($PrintGeneratedBlock) {
    Write-Output $startMarker
    Write-Output $generatedBody
    Write-Output $endMarker
    Write-Host ('生成ブロックを出力しました: msc=63, education=30, chapters={0}' -f $allChapterPaths.Count)
    exit 0
}

if ($WriteLedger) {
    $generatedBlock = $startMarker + [string][char]10 + $generatedBody + [string][char]10 + $endMarker
    $newLedgerText = $null
    if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) {
        $newLedgerText = @(
            '# 数学分野の網羅性台帳',
            '',
            'この台帳の自動生成範囲は `metadata/coverage.json` を正本とします。手作業で表を修正せず、JSONを更新してから検証スクリプトを実行してください。',
            '',
            $generatedBlock,
            ''
        ) -join [string][char]10
    }
    else {
        $existingLedgerText = Read-StrictUtf8Text -Path $ledgerPath -DisplayPath 'COVERAGE.md'
        Stop-IfErrors
        $normalizedExisting = Normalize-Newlines -Text $existingLedgerText
        $startCount = [regex]::Matches($normalizedExisting, [regex]::Escape($startMarker)).Count
        $endCount = [regex]::Matches($normalizedExisting, [regex]::Escape($endMarker)).Count
        if ($startCount -ne 1 -or $endCount -ne 1) {
            Add-Error ('-WriteLedgerは既存COVERAGE.mdの生成マーカーが開始・終了各一件の場合だけ置換できます: begin={0}, end={1}' -f $startCount, $endCount)
            Stop-IfErrors
        }
        $replacePattern = [regex]::Escape($startMarker) + '.*?' + [regex]::Escape($endMarker)
        $match = [regex]::Match($normalizedExisting, $replacePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if (-not $match.Success) {
            Add-Error '-WriteLedgerで置換できる生成ブロックがCOVERAGE.mdにありません。'
            Stop-IfErrors
        }
        $newLedgerText = $normalizedExisting.Substring(0, $match.Index) + $generatedBlock + $normalizedExisting.Substring($match.Index + $match.Length)
    }

    try {
        $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($ledgerPath, $newLedgerText, $utf8WithoutBom)
    }
    catch {
        Add-Error ('COVERAGE.mdを書き込めません: {0}' -f $_.Exception.Message)
        Stop-IfErrors
    }
    Write-Host ('COVERAGE.mdの生成ブロックを更新しました: msc=63, education=30, chapters={0}' -f $allChapterPaths.Count)
    exit 0
}

if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) {
    Add-Error 'COVERAGE.mdがありません。-PrintGeneratedBlockで期待ブロックを確認できます。'
}
else {
    $ledgerText = Read-StrictUtf8Text -Path $ledgerPath -DisplayPath 'COVERAGE.md'
    if ($null -ne $ledgerText) {
        $normalizedLedger = Normalize-Newlines -Text $ledgerText
        $startCount = [regex]::Matches($normalizedLedger, [regex]::Escape($startMarker)).Count
        $endCount = [regex]::Matches($normalizedLedger, [regex]::Escape($endMarker)).Count
        if ($startCount -ne 1 -or $endCount -ne 1) {
            Add-Error ('COVERAGE.mdの生成マーカーは開始・終了を各一件だけ置かなければなりません: begin={0}, end={1}' -f $startCount, $endCount)
        }
        else {
            $pattern = [regex]::Escape($startMarker) + '\n(?<body>.*?)\n' + [regex]::Escape($endMarker)
            $matches = [regex]::Matches($normalizedLedger, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
            if ($matches.Count -ne 1) {
                Add-Error 'COVERAGE.mdの生成マーカーはそれぞれ独立した行に正しい順序で置いてください。'
            }
            else {
                $actualBody = $matches[0].Groups['body'].Value
                if ($actualBody -cne $generatedBody) {
                    $expectedLines = @($generatedBody.Split([char]10))
                    $actualLines = @($actualBody.Split([char]10))
                    $limit = [Math]::Min($expectedLines.Count, $actualLines.Count)
                    $difference = $null
                    for ($index = 0; $index -lt $limit; $index++) {
                        if ($expectedLines[$index] -cne $actualLines[$index]) {
                            $difference = '生成ブロック内の行{0}: expected={1}, actual={2}' -f ($index + 1), $expectedLines[$index], $actualLines[$index]
                            break
                        }
                    }
                    if ($null -eq $difference) {
                        $difference = '生成ブロックの行数が異なります: expected={0}, actual={1}' -f $expectedLines.Count, $actualLines.Count
                    }
                    Add-Error ('COVERAGE.mdの生成ブロックがmetadata/coverage.jsonと一致しません。{0}' -f $difference)
                }
            }
        }
    }
}
Stop-IfErrors

Write-Host (
    'カバレッジ検証に成功しました: msc=63 (unstarted={0}, overview={1}, learnable={2}, research-targets={3}), education=30 (unstarted={4}, overview={5}, learnable={6}, research-targets={7}), chapters={8}' -f
    $mscCounts['unstarted'], $mscCounts['overview'], $mscCounts['learnable'], $mscResearchTargetCount,
    $educationCounts['unstarted'], $educationCounts['overview'], $educationCounts['learnable'], $educationResearchTargetCount,
    $allChapterPaths.Count
)
exit 0
