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
$notationPath = Join-Path $root 'metadata\notation.json'
$dependencyPath = Join-Path $root 'metadata\dependencies.json'
$sourcesPath = Join-Path $root 'SOURCES.md'
$ledgerPath = Join-Path $root 'book\記号と用語.md'
$errors = New-Object System.Collections.ArrayList
$strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)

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

$requiredCategoryIds = @(
    'number-set',
    'equality-order',
    'arithmetic',
    'interval',
    'set-relation',
    'mapping',
    'logic',
    'unit'
)

$requiredSymbolIds = @(
    'SYM-NATURAL', 'SYM-INTEGER', 'SYM-RATIONAL', 'SYM-REAL', 'SYM-COMPLEX',
    'SYM-EQ', 'SYM-NE', 'SYM-LT', 'SYM-LE', 'SYM-GT', 'SYM-GE', 'SYM-APPROX',
    'SYM-ADD', 'SYM-SUBTRACT', 'SYM-ADDITIVE-INVERSE', 'SYM-MULTIPLY', 'SYM-DIVIDE', 'SYM-FRACTION', 'SYM-POWER', 'SYM-ABS',
    'SYM-INTERVAL-OPEN', 'SYM-INTERVAL-CLOSED', 'SYM-INTERVAL-HALF-OPEN', 'SYM-UNBOUNDED-INTERVAL',
    'SYM-MEMBER', 'SYM-NOT-MEMBER', 'SYM-SUBSETEQ', 'SYM-PROPER-SUBSET', 'SYM-SET-BUILDER',
    'SYM-MAP-DECLARATION', 'SYM-MAPS-TO', 'SYM-COMPOSITION', 'SYM-INVERSE-MAP', 'SYM-PREIMAGE',
    'SYM-NOT', 'SYM-AND', 'SYM-OR', 'SYM-IMPLIES', 'SYM-IFF', 'SYM-FORALL', 'SYM-EXISTS',
    'CONV-QUANTITY-UNIT-SPACE', 'CONV-UPRIGHT-UNIT', 'CONV-SQUARED-CUBED-UNIT', 'CONV-PERCENT'
)

$requiredTermIds = @(
    'TERM-MAP', 'TERM-FUNCTION', 'TERM-DOMAIN', 'TERM-CODOMAIN', 'TERM-IMAGE', 'TERM-RANGE',
    'TERM-PREIMAGE', 'TERM-COMPOSITION', 'TERM-INVERSE-MAP', 'TERM-PROPOSITION', 'TERM-IMPLICATION',
    'TERM-EQUIVALENCE', 'TERM-NECESSARY', 'TERM-SUFFICIENT', 'TERM-QUANTIFIER'
)

$requiredExceptionIds = @(
    'EXC-ARROW-DEPENDENCY',
    'EXC-ARROW-LIMIT',
    'EXC-INVERSE-GROUP',
    'EXC-PARENS-ORDERED-PAIR',
    'EXC-BAR-SET-BUILDER',
    'EXC-CARTESIAN-PRODUCT',
    'EXC-IDENTITY-MORPHISM'
)

$requiredLedgerReferences = @(
    [pscustomobject]@{ Path = 'README.md'; Pattern = '(?m)\[記号と用語\]\(book/記号と用語\.md\)' },
    [pscustomobject]@{ Path = 'book/SUMMARY.md'; Pattern = '(?m)\[記号と用語\]\(記号と用語\.md\)' },
    [pscustomobject]@{ Path = 'book/00-読み方.md'; Pattern = '(?m)\[記号と用語\]\(記号と用語\.md\)' },
    [pscustomobject]@{ Path = 'CONTRIBUTING.md'; Pattern = '(?m)\[記号と用語\]\(book/記号と用語\.md\)' }
)

$forbiddenVariants = @(
    [pscustomobject]@{
        Code = 'AMBIGUOUS_SUBSET'
        Pattern = '\\subset(?!eq|neq)'
        Message = '曖昧な\subsetを使用せず、包含は\subseteq、真包含は\subsetneqを使用してください。'
    },
    [pscustomobject]@{
        Code = 'EMPTYSET_VARIANT'
        Pattern = '\\emptyset'
        Message = '空集合は正準形\varnothingを使用してください。'
    },
    [pscustomobject]@{
        Code = 'NEGATION_VARIANT'
        Pattern = '\\neg(?![A-Za-z])'
        Message = '否定は正準形\lnotを使用してください。'
    },
    [pscustomobject]@{
        Code = 'IFF_VARIANT'
        Pattern = '\\iff(?![A-Za-z])'
        Message = '論理的同値は正準形\Leftrightarrowを使用してください。'
    },
    [pscustomobject]@{
        Code = 'IMPLIES_VARIANT'
        Pattern = '\\implies(?![A-Za-z])'
        Message = '含意は正準形\Rightarrowを使用してください。'
    },
    [pscustomobject]@{
        Code = 'NOT_EQUALS_VARIANT'
        Pattern = '\\not='
        Message = '不等号は正準形\neを使用してください。'
    }
)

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
        Write-Host ('記号・用語検証に失敗しました: error={0}' -f $errors.Count)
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

function Normalize-Newlines {
    param([Parameter(Mandatory = $true)][string]$Text)
    $crlf = [string][char]13 + [string][char]10
    return $Text.Replace($crlf, [string][char]10).Replace([string][char]13, [string][char]10)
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

    # Windows PowerShell 5.1のConvertFrom-Jsonは同名キーを最後の値で上書きするため、
    # object scopeごとのキーを解析前に検査する。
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
                        # JSON構文エラーは後段のConvertFrom-Jsonで報告する。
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

function Test-NonEmptyText {
    param(
        $Value,
        [Parameter(Mandatory = $true)][string]$Context,
        [switch]$AllowMarkdownPipe
    )

    if (-not ($Value -is [string]) -or [string]::IsNullOrWhiteSpace([string]$Value)) {
        Add-Error ('{0}は空でない文字列でなければなりません。' -f $Context)
        return $false
    }
    if ($Value.IndexOf([char]10) -ge 0 -or $Value.IndexOf([char]13) -ge 0) {
        Add-Error ('{0}には改行を使用できません。' -f $Context)
        return $false
    }
    if (-not $AllowMarkdownPipe -and $Value.Contains('|')) {
        Add-Error ('{0}にはMarkdown表区切り文字|を使用できません。' -f $Context)
        return $false
    }
    return $true
}

try {
    $tokyoTimeZone = [System.TimeZoneInfo]::FindSystemTimeZoneById('Tokyo Standard Time')
    $todayInTokyo = [System.TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $tokyoTimeZone).Date
}
catch {
    # JSTは夏時間を持たないため、タイムゾーン取得不能時はUTC+9で代替する。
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

function Get-RepositoryPath {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $full = [System.IO.Path]::GetFullPath($FullName)
    if (-not $full.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }
    return $full.Substring($rootPrefix.Length).Replace('\', '/')
}

function Resolve-BookPath {
    param(
        $Value,
        [Parameter(Mandatory = $true)][string]$Context,
        [switch]$RequireDependencyNode
    )

    if (-not ($Value -is [string]) -or [string]::IsNullOrWhiteSpace([string]$Value)) {
        Add-Error ('{0}は空でない文字列パスでなければなりません。' -f $Context)
        return $null
    }
    $path = [string]$Value
    if ([System.IO.Path]::IsPathRooted($path) -or $path.Contains('\') -or -not $path.StartsWith('book/', [System.StringComparison]::Ordinal) -or -not $path.EndsWith('.md', [System.StringComparison]::Ordinal)) {
        Add-Error ('{0}はbook/から始まる相対Markdownパスでなければなりません: {1}' -f $Context, $path)
        return $null
    }
    $segments = @($path.Split('/'))
    if (@($segments | Where-Object { $_ -eq '' -or $_ -eq '.' -or $_ -eq '..' }).Count -gt 0) {
        Add-Error ('{0}は正規化済みパスでなければなりません: {1}' -f $Context, $path)
        return $null
    }
    try {
        $fullPath = [System.IO.Path]::GetFullPath((Join-Path $root ($path.Replace('/', [System.IO.Path]::DirectorySeparatorChar))))
        $repositoryPath = Get-RepositoryPath -FullName $fullPath
    }
    catch {
        Add-Error ('{0}を解決できません: {1} ({2})' -f $Context, $path, $_.Exception.Message)
        return $null
    }
    if ($null -eq $repositoryPath -or $repositoryPath -cne $path) {
        Add-Error ('{0}がリポジトリ内の正規パスではありません: {1}' -f $Context, $path)
        return $null
    }
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        Add-Error ('{0}のファイルがありません: {1}' -f $Context, $path)
    }
    if ($RequireDependencyNode -and -not $dependencyPathSet.Contains($path)) {
        Add-Error ('{0}がmetadata/dependencies.jsonの章に登録されていません: {1}' -f $Context, $path)
    }
    return [pscustomobject]@{ RepositoryPath = $path; FullPath = $fullPath }
}

$headingCache = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)

function Get-MarkdownHeadingCounts {
    param(
        [Parameter(Mandatory = $true)][string]$RepositoryPath,
        [Parameter(Mandatory = $true)][string]$FullPath
    )

    if ($headingCache.ContainsKey($RepositoryPath)) {
        return $headingCache[$RepositoryPath]
    }
    $counts = New-Object 'System.Collections.Generic.Dictionary[string,int]' ([System.StringComparer]::Ordinal)
    $text = Read-StrictUtf8Text -Path $FullPath -DisplayPath $RepositoryPath
    if ($null -ne $text) {
        $insideFence = $false
        $fenceCharacter = $null
        foreach ($line in (Normalize-Newlines -Text $text).Split([char]10)) {
            if ($line -match '^[ \t]*(?<fence>`{3,}|~{3,})') {
                $character = $Matches['fence'].Substring(0, 1)
                if (-not $insideFence) {
                    $insideFence = $true
                    $fenceCharacter = $character
                }
                elseif ($character -ceq $fenceCharacter) {
                    $insideFence = $false
                    $fenceCharacter = $null
                }
                continue
            }
            if ($insideFence) {
                continue
            }
            if ($line -match '^#{1,6}[ \t]+(?<heading>.*?)[ \t]*#*[ \t]*$') {
                $heading = $Matches['heading'].Trim()
                if ($counts.ContainsKey($heading)) {
                    $counts[$heading]++
                }
                else {
                    $counts.Add($heading, 1)
                }
            }
        }
    }
    $headingCache.Add($RepositoryPath, $counts)
    return $counts
}

function Test-DefinedAt {
    param(
        [Parameter(Mandatory = $true)][AllowNull()]$DefinedAt,
        [Parameter(Mandatory = $true)][string]$Context
    )

    if (-not (Test-ObjectShape -Object $DefinedAt -Context $Context -Required @('path', 'heading'))) {
        return $false
    }
    $headingIsValid = Test-NonEmptyText -Value $DefinedAt.heading -Context ($Context + '.heading')
    $heading = [string]$DefinedAt.heading
    if ($headingIsValid -and [string]::IsNullOrWhiteSpace((ConvertTo-HeadingSlug -Heading $heading))) {
        Add-Error ('{0}.headingからGitHub見出しslugを生成できません: {1}' -f $Context, $heading)
    }
    $resolved = Resolve-BookPath -Value $DefinedAt.path -Context ($Context + '.path') -RequireDependencyNode
    if ($null -eq $resolved -or -not (Test-Path -LiteralPath $resolved.FullPath -PathType Leaf)) {
        return $false
    }
    $counts = Get-MarkdownHeadingCounts -RepositoryPath $resolved.RepositoryPath -FullPath $resolved.FullPath
    if (-not $counts.ContainsKey($heading)) {
        Add-Error ('{0}.headingが章内にありません: {1} § {2}' -f $Context, $resolved.RepositoryPath, $heading)
        return $false
    }
    if ($counts[$heading] -ne 1) {
        Add-Error ('{0}.headingは章内で一意でなければなりません: {1} § {2} (count={3})' -f $Context, $resolved.RepositoryPath, $heading, $counts[$heading])
        return $false
    }
    return $true
}

function Test-StringArray {
    param(
        [Parameter(Mandatory = $true)][AllowNull()]$Value,
        [Parameter(Mandatory = $true)][string]$Context,
        [switch]$AllowEmpty,
        [string]$ItemPattern = $null
    )

    if (-not ($Value -is [System.Array])) {
        Add-Error ('{0}はJSON配列でなければなりません。' -f $Context)
        return $false
    }
    if (-not $AllowEmpty -and $Value.Count -eq 0) {
        Add-Error ('{0}は一件以上必要です。' -f $Context)
        return $false
    }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    $valid = $true
    foreach ($item in $Value) {
        if (-not ($item -is [string]) -or [string]::IsNullOrWhiteSpace([string]$item)) {
            Add-Error ('{0}には空でない文字列だけを使用できます。' -f $Context)
            $valid = $false
            continue
        }
        $text = [string]$item
        if ($null -ne $ItemPattern -and $text -cnotmatch $ItemPattern) {
            Add-Error ('{0}に不正な値があります: {1}' -f $Context, $text)
            $valid = $false
        }
        if (-not $seen.Add($text)) {
            Add-Error ('{0}に値が重複しています: {1}' -f $Context, $text)
            $valid = $false
        }
    }
    return $valid
}

function Escape-MarkdownCell {
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text)
    return $Text.Replace('|', '\|').Replace([string][char]13, '').Replace([string][char]10, '<br>')
}

function ConvertTo-HeadingSlug {
    param([Parameter(Mandatory = $true)][string]$Heading)

    # scripts/validate.ps1のMarkdownリンク検証と同じ規則でGitHub見出しslugを作る。
    $value = $Heading
    $value = [regex]::Replace($value, '<[^>]+>', '')
    $value = [regex]::Replace($value, '!\[([^\]]*)\]\([^\)]*\)', '$1')
    $value = [regex]::Replace($value, '\[([^\]]+)\]\([^\)]*\)', '$1')
    $value = $value.Replace('`', '').ToLowerInvariant()
    $value = [regex]::Replace($value, '[^\p{L}\p{M}\p{N}\p{Pc}\-\s]', '')
    $value = [regex]::Replace($value.Trim(), '\s', '-')
    return $value
}

function Remove-InlineCodeSpans {
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Line)

    # CommonMarkの同じ長さのバッククォートで閉じる、行内のコードスパンを空白へ置換する。
    # 改行をまたぐコードスパンは扱わないが、通常のMarkdown本文での誤検知を避けられる。
    $pattern = '(?<!`)(?<ticks>`+)(?!`).*?(?<!`)\k<ticks>(?!`)'
    $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{
        param($match)
        return (' ' * $match.Length)
    }
    return [regex]::Replace($Line, $pattern, $evaluator)
}

function Format-IdList {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Array]$Ids)
    if ($Ids.Count -eq 0) {
        return '—'
    }
    return (@($Ids | ForEach-Object { '`' + (Escape-MarkdownCell -Text ([string]$_)) + '`' }) -join '<br>')
}

function Format-DefinedAt {
    param([Parameter(Mandatory = $true)]$DefinedAt)
    $path = [string]$DefinedAt.path
    $target = if ($path.StartsWith('book/', [System.StringComparison]::Ordinal)) { $path.Substring(5) } else { $path }
    $slug = ConvertTo-HeadingSlug -Heading ([string]$DefinedAt.heading)
    $label = (Escape-MarkdownCell -Text $path) + ' — ' + (Escape-MarkdownCell -Text ([string]$DefinedAt.heading))
    return ('[{0}]({1}#{2})' -f $label, $target, $slug)
}

function Format-ScopePaths {
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Array]$Paths)
    if ($Paths.Count -eq 0) {
        return '—'
    }
    $items = New-Object System.Collections.ArrayList
    foreach ($rawPath in $Paths) {
        $path = [string]$rawPath
        $target = if ($path.StartsWith('book/', [System.StringComparison]::Ordinal)) { $path.Substring(5) } else { $path }
        [void]$items.Add(('[{0}]({1})' -f (Escape-MarkdownCell -Text $path), $target))
    }
    return ($items -join '<br>')
}

foreach ($requiredFile in @(
    [pscustomobject]@{ Path = $notationPath; Display = 'metadata/notation.json' },
    [pscustomobject]@{ Path = $dependencyPath; Display = 'metadata/dependencies.json' },
    [pscustomobject]@{ Path = $sourcesPath; Display = 'SOURCES.md' }
)) {
    if (-not (Test-Path -LiteralPath $requiredFile.Path -PathType Leaf)) {
        Add-Error ('{0}がありません。' -f $requiredFile.Display)
    }
}
Stop-IfErrors

$notationText = Read-StrictUtf8Text -Path $notationPath -DisplayPath 'metadata/notation.json'
$dependencyText = Read-StrictUtf8Text -Path $dependencyPath -DisplayPath 'metadata/dependencies.json'
$sourcesText = Read-StrictUtf8Text -Path $sourcesPath -DisplayPath 'SOURCES.md'
foreach ($reference in $requiredLedgerReferences) {
    $fullPath = Join-Path $root ([string]$reference.Path).Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        Add-Error ('記号正本への必須導線ファイルがありません: {0}' -f $reference.Path)
        continue
    }
    $referenceText = Read-StrictUtf8Text -Path $fullPath -DisplayPath ([string]$reference.Path)
    if ($null -ne $referenceText -and -not [regex]::IsMatch($referenceText, [string]$reference.Pattern)) {
        Add-Error ('記号正本への必須リンクがありません: {0}' -f $reference.Path)
    }
}
Stop-IfErrors

$notation = ConvertFrom-StrictJson -Text $notationText -DisplayPath 'metadata/notation.json'
$dependencies = ConvertFrom-StrictJson -Text $dependencyText -DisplayPath 'metadata/dependencies.json'
Stop-IfErrors

$rootRequired = @('schemaVersion', 'ledgerPath', 'lastChecked', 'sourceIds', 'categories', 'symbols', 'terms', 'exceptions')
if (-not (Test-ObjectShape -Object $notation -Context 'notation.jsonのルート' -Required $rootRequired)) {
    Stop-IfErrors
}
if (-not (Test-JsonInteger $notation.schemaVersion) -or $notation.schemaVersion -ne 1) {
    Add-Error ('schemaVersionは整数1でなければなりません: {0}' -f $notation.schemaVersion)
}
if (-not ($notation.ledgerPath -is [string]) -or $notation.ledgerPath -cne 'book/記号と用語.md') {
    Add-Error 'ledgerPathはbook/記号と用語.mdでなければなりません。'
}
[void](Test-IsoDate -Value $notation.lastChecked -Context 'notation.jsonのルート.lastChecked')
foreach ($arrayProperty in @('categories', 'symbols', 'terms', 'exceptions')) {
    if (-not ($notation.$arrayProperty -is [System.Array])) {
        Add-Error ('notation.jsonの{0}はJSON配列でなければなりません。' -f $arrayProperty)
    }
}
[void](Test-StringArray -Value $notation.sourceIds -Context 'notation.jsonのsourceIds' -ItemPattern '^SRC-[A-Z0-9]+(?:[.-][A-Z0-9]+)*$')
Stop-IfErrors

$sourceIdSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
foreach ($match in [regex]::Matches($sourcesText, '(?m)^#### (?<id>SRC-[A-Z0-9]+(?:[.-][A-Z0-9]+)*)[ \t]*$')) {
    $sourceId = $match.Groups['id'].Value
    if (-not $sourceIdSet.Add($sourceId)) {
        Add-Error ('SOURCES.mdに出典IDが重複しています: {0}' -f $sourceId)
    }
}
foreach ($sourceId in $notation.sourceIds) {
    if (-not $sourceIdSet.Contains([string]$sourceId)) {
        Add-Error ('notation.jsonのsourceIdsがSOURCES.mdにありません: {0}' -f $sourceId)
    }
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

$categoryById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$categoryRequired = @('id', 'labelJa')
foreach ($category in $notation.categories) {
    $identity = if ($null -ne $category -and (Test-ObjectProperty -Object $category -Name 'id')) { [string]$category.id } else { '?' }
    $context = 'categories[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $category -Context $context -Required $categoryRequired)) {
        continue
    }
    if (-not ($category.id -is [string]) -or $category.id -cnotmatch '^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$') {
        Add-Error ('{0}.idが不正です: {1}' -f $context, $category.id)
    }
    elseif ($categoryById.ContainsKey([string]$category.id)) {
        Add-Error ('categoriesにIDが重複しています: {0}' -f $category.id)
    }
    else {
        $categoryById.Add([string]$category.id, $category)
    }
    [void](Test-NonEmptyText -Value $category.labelJa -Context ($context + '.labelJa'))
}
foreach ($requiredId in $requiredCategoryIds) {
    if (-not $categoryById.ContainsKey($requiredId)) {
        Add-Error ('必須カテゴリがありません: {0}' -f $requiredId)
    }
}
Stop-IfErrors

$symbolById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$canonicalLatexSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$symbolRequired = @('id', 'categoryId', 'canonicalLatex', 'readingJa', 'meaningJa', 'definedAt', 'relatedTermIds')
$symbolOptional = @('variants', 'examples', 'notesJa', 'relatedSymbolIds')
foreach ($symbol in $notation.symbols) {
    $identity = if ($null -ne $symbol -and (Test-ObjectProperty -Object $symbol -Name 'id')) { [string]$symbol.id } else { '?' }
    $context = 'symbols[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $symbol -Context $context -Required $symbolRequired -Optional $symbolOptional)) {
        continue
    }
    if (-not ($symbol.id -is [string]) -or $symbol.id -cnotmatch '^(?:SYM|CONV)-[A-Z0-9]+(?:-[A-Z0-9]+)*$') {
        Add-Error ('{0}.idが不正です: {1}' -f $context, $symbol.id)
    }
    elseif ($symbolById.ContainsKey([string]$symbol.id)) {
        Add-Error ('symbolsにIDが重複しています: {0}' -f $symbol.id)
    }
    else {
        $symbolById.Add([string]$symbol.id, $symbol)
    }
    if (-not ($symbol.categoryId -is [string]) -or -not $categoryById.ContainsKey([string]$symbol.categoryId)) {
        Add-Error ('{0}.categoryIdが未知です: {1}' -f $context, $symbol.categoryId)
    }
    if (Test-NonEmptyText -Value $symbol.canonicalLatex -Context ($context + '.canonicalLatex') -AllowMarkdownPipe) {
        if (-not $canonicalLatexSet.Add([string]$symbol.canonicalLatex)) {
            Add-Error ('symbolsのcanonicalLatexが重複しています: {0}' -f $symbol.canonicalLatex)
        }
        foreach ($rule in $forbiddenVariants) {
            if ([regex]::IsMatch([string]$symbol.canonicalLatex, $rule.Pattern)) {
                Add-Error ('{0}.canonicalLatexに禁止variantがあります [{1}]: {2}' -f $context, $rule.Code, $rule.Message)
            }
        }
    }
    [void](Test-NonEmptyText -Value $symbol.readingJa -Context ($context + '.readingJa'))
    if (Test-NonEmptyText -Value $symbol.meaningJa -Context ($context + '.meaningJa')) {
        if ([string]$symbol.meaningJa -match '\\') {
            Add-Error ('{0}.meaningJaに生のLaTeXコマンドを含めず、日本語の本文として記述してください。' -f $context)
        }
    }
    [void](Test-DefinedAt -DefinedAt $symbol.definedAt -Context ($context + '.definedAt'))
    [void](Test-StringArray -Value $symbol.relatedTermIds -Context ($context + '.relatedTermIds') -AllowEmpty -ItemPattern '^TERM-[A-Z0-9]+(?:-[A-Z0-9]+)*$')

    if (Test-ObjectProperty -Object $symbol -Name 'relatedSymbolIds') {
        [void](Test-StringArray -Value $symbol.relatedSymbolIds -Context ($context + '.relatedSymbolIds') -AllowEmpty -ItemPattern '^(?:SYM|CONV)-[A-Z0-9]+(?:-[A-Z0-9]+)*$')
    }
    if (Test-ObjectProperty -Object $symbol -Name 'examples') {
        [void](Test-StringArray -Value $symbol.examples -Context ($context + '.examples') -AllowEmpty)
    }
    if (Test-ObjectProperty -Object $symbol -Name 'notesJa') {
        [void](Test-NonEmptyText -Value $symbol.notesJa -Context ($context + '.notesJa'))
    }
    if (Test-ObjectProperty -Object $symbol -Name 'variants') {
        if (-not ($symbol.variants -is [System.Array])) {
            Add-Error ('{0}.variantsはJSON配列でなければなりません。' -f $context)
        }
        else {
            $variantIndex = 0
            foreach ($variant in $symbol.variants) {
                $variantIndex++
                $variantContext = $context + '.variants[' + $variantIndex + ']'
                if (-not (Test-ObjectShape -Object $variant -Context $variantContext -Required @('sourceForm', 'policy', 'scopeJa'))) {
                    continue
                }
                [void](Test-NonEmptyText -Value $variant.sourceForm -Context ($variantContext + '.sourceForm') -AllowMarkdownPipe)
                if (-not ($variant.policy -is [string]) -or @('allowed', 'discouraged', 'forbidden') -cnotcontains [string]$variant.policy) {
                    Add-Error ('{0}.policyが不正です: {1}' -f $variantContext, $variant.policy)
                }
                [void](Test-NonEmptyText -Value $variant.scopeJa -Context ($variantContext + '.scopeJa'))
            }
        }
    }
}
foreach ($requiredId in $requiredSymbolIds) {
    if (-not $symbolById.ContainsKey($requiredId)) {
        Add-Error ('必須の記号・規則IDがありません: {0}' -f $requiredId)
    }
}
Stop-IfErrors

$termById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$headwordSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$termRequired = @('id', 'categoryId', 'headwordJa', 'readingJa', 'definitionJa', 'definedAt', 'relatedSymbolIds')
$termOptional = @('aliases', 'relatedTermIds', 'notesJa')
foreach ($term in $notation.terms) {
    $identity = if ($null -ne $term -and (Test-ObjectProperty -Object $term -Name 'id')) { [string]$term.id } else { '?' }
    $context = 'terms[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $term -Context $context -Required $termRequired -Optional $termOptional)) {
        continue
    }
    if (-not ($term.id -is [string]) -or $term.id -cnotmatch '^TERM-[A-Z0-9]+(?:-[A-Z0-9]+)*$') {
        Add-Error ('{0}.idが不正です: {1}' -f $context, $term.id)
    }
    elseif ($termById.ContainsKey([string]$term.id)) {
        Add-Error ('termsにIDが重複しています: {0}' -f $term.id)
    }
    else {
        $termById.Add([string]$term.id, $term)
    }
    if (-not ($term.categoryId -is [string]) -or -not $categoryById.ContainsKey([string]$term.categoryId)) {
        Add-Error ('{0}.categoryIdが未知です: {1}' -f $context, $term.categoryId)
    }
    if (Test-NonEmptyText -Value $term.headwordJa -Context ($context + '.headwordJa')) {
        if (-not $headwordSet.Add([string]$term.headwordJa)) {
            Add-Error ('termsのheadwordJaが重複しています: {0}' -f $term.headwordJa)
        }
    }
    [void](Test-NonEmptyText -Value $term.readingJa -Context ($context + '.readingJa'))
    if (Test-NonEmptyText -Value $term.definitionJa -Context ($context + '.definitionJa')) {
        if ([string]$term.definitionJa -match '\\') {
            Add-Error ('{0}.definitionJaに生のLaTeXコマンドを含めず、日本語の本文として記述してください。' -f $context)
        }
    }
    [void](Test-DefinedAt -DefinedAt $term.definedAt -Context ($context + '.definedAt'))
    [void](Test-StringArray -Value $term.relatedSymbolIds -Context ($context + '.relatedSymbolIds') -AllowEmpty -ItemPattern '^(?:SYM|CONV)-[A-Z0-9]+(?:-[A-Z0-9]+)*$')

    if (Test-ObjectProperty -Object $term -Name 'relatedTermIds') {
        [void](Test-StringArray -Value $term.relatedTermIds -Context ($context + '.relatedTermIds') -AllowEmpty -ItemPattern '^TERM-[A-Z0-9]+(?:-[A-Z0-9]+)*$')
    }
    if (Test-ObjectProperty -Object $term -Name 'notesJa') {
        [void](Test-NonEmptyText -Value $term.notesJa -Context ($context + '.notesJa'))
    }
    if (Test-ObjectProperty -Object $term -Name 'aliases') {
        if (-not ($term.aliases -is [System.Array])) {
            Add-Error ('{0}.aliasesはJSON配列でなければなりません。' -f $context)
        }
        else {
            $aliasIndex = 0
            foreach ($alias in $term.aliases) {
                $aliasIndex++
                $aliasContext = $context + '.aliases[' + $aliasIndex + ']'
                if (-not (Test-ObjectShape -Object $alias -Context $aliasContext -Required @('text', 'scopeJa'))) {
                    continue
                }
                [void](Test-NonEmptyText -Value $alias.text -Context ($aliasContext + '.text'))
                [void](Test-NonEmptyText -Value $alias.scopeJa -Context ($aliasContext + '.scopeJa'))
            }
        }
    }
}
foreach ($requiredId in $requiredTermIds) {
    if (-not $termById.ContainsKey($requiredId)) {
        Add-Error ('必須の用語IDがありません: {0}' -f $requiredId)
    }
}
Stop-IfErrors

$exceptionById = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$exceptionRequired = @('id', 'tokenOrLatex', 'scopePaths', 'meaningJa', 'ruleJa', 'localLegendRequired')
foreach ($exception in $notation.exceptions) {
    $identity = if ($null -ne $exception -and (Test-ObjectProperty -Object $exception -Name 'id')) { [string]$exception.id } else { '?' }
    $context = 'exceptions[' + $identity + ']'
    if (-not (Test-ObjectShape -Object $exception -Context $context -Required $exceptionRequired -Optional @('notesJa'))) {
        continue
    }
    if (-not ($exception.id -is [string]) -or $exception.id -cnotmatch '^EXC-[A-Z0-9]+(?:-[A-Z0-9]+)*$') {
        Add-Error ('{0}.idが不正です: {1}' -f $context, $exception.id)
    }
    elseif ($exceptionById.ContainsKey([string]$exception.id)) {
        Add-Error ('exceptionsにIDが重複しています: {0}' -f $exception.id)
    }
    else {
        $exceptionById.Add([string]$exception.id, $exception)
    }
    [void](Test-NonEmptyText -Value $exception.tokenOrLatex -Context ($context + '.tokenOrLatex') -AllowMarkdownPipe)
    if (Test-NonEmptyText -Value $exception.meaningJa -Context ($context + '.meaningJa')) {
        if ([string]$exception.meaningJa -match '\\') {
            Add-Error ('{0}.meaningJaに生のLaTeXコマンドを含めず、日本語の本文として記述してください。' -f $context)
        }
    }
    if (Test-NonEmptyText -Value $exception.ruleJa -Context ($context + '.ruleJa')) {
        if ([string]$exception.ruleJa -match '\\') {
            Add-Error ('{0}.ruleJaに生のLaTeXコマンドを含めず、日本語の本文として記述してください。' -f $context)
        }
    }
    if (-not ($exception.localLegendRequired -is [bool])) {
        Add-Error ('{0}.localLegendRequiredは真偽値でなければなりません。' -f $context)
    }
    if (Test-StringArray -Value $exception.scopePaths -Context ($context + '.scopePaths')) {
        foreach ($scopePath in $exception.scopePaths) {
            [void](Resolve-BookPath -Value $scopePath -Context ($context + '.scopePaths'))
        }
    }
    if (Test-ObjectProperty -Object $exception -Name 'notesJa') {
        [void](Test-NonEmptyText -Value $exception.notesJa -Context ($context + '.notesJa'))
    }
}
foreach ($requiredId in $requiredExceptionIds) {
    if (-not $exceptionById.ContainsKey($requiredId)) {
        Add-Error ('必須の例外規則IDがありません: {0}' -f $requiredId)
    }
}
Stop-IfErrors

# 記号・用語間の参照は存在するだけでなく、両側から同じ関係を記録する。
foreach ($symbol in $notation.symbols) {
    foreach ($termId in $symbol.relatedTermIds) {
        $id = [string]$termId
        if (-not $termById.ContainsKey($id)) {
            Add-Error ('{0}.relatedTermIdsが未知の用語を参照しています: {1}' -f $symbol.id, $id)
            continue
        }
        if (@($termById[$id].relatedSymbolIds) -cnotcontains [string]$symbol.id) {
            Add-Error ('相互参照が片方向です: {0} -> {1}。用語側のrelatedSymbolIdsにも追加してください。' -f $symbol.id, $id)
        }
    }
    if (Test-ObjectProperty -Object $symbol -Name 'relatedSymbolIds') {
        foreach ($relatedId in $symbol.relatedSymbolIds) {
            if (-not $symbolById.ContainsKey([string]$relatedId)) {
                Add-Error ('{0}.relatedSymbolIdsが未知の記号を参照しています: {1}' -f $symbol.id, $relatedId)
            }
        }
    }
}
foreach ($term in $notation.terms) {
    foreach ($symbolId in $term.relatedSymbolIds) {
        $id = [string]$symbolId
        if (-not $symbolById.ContainsKey($id)) {
            Add-Error ('{0}.relatedSymbolIdsが未知の記号を参照しています: {1}' -f $term.id, $id)
            continue
        }
        if (@($symbolById[$id].relatedTermIds) -cnotcontains [string]$term.id) {
            Add-Error ('相互参照が片方向です: {0} -> {1}。記号側のrelatedTermIdsにも追加してください。' -f $term.id, $id)
        }
    }
    if (Test-ObjectProperty -Object $term -Name 'relatedTermIds') {
        foreach ($relatedId in $term.relatedTermIds) {
            if (-not $termById.ContainsKey([string]$relatedId)) {
                Add-Error ('{0}.relatedTermIdsが未知の用語を参照しています: {1}' -f $term.id, $relatedId)
            }
        }
    }
}
Stop-IfErrors

# GitHubで数式として表示されない旧MathJax区切りを本文から排除する。
# コードフェンスと通常の行内コードスパンは、記法を説明するための例なので走査対象外とする。
$legacyMathDelimiters = @('\(', '\)', '\[', '\]')
$bookRoot = Join-Path $root 'book'
foreach ($file in (Get-ChildItem -LiteralPath $bookRoot -File -Filter '*.md' | Sort-Object FullName)) {
    $repositoryPath = Get-RepositoryPath -FullName $file.FullName
    $text = Read-StrictUtf8Text -Path $file.FullName -DisplayPath $repositoryPath
    if ($null -eq $text) {
        continue
    }
    $insideFence = $false
    $fenceCharacter = $null
    $fenceLength = 0
    $lineNumber = 0
    foreach ($line in (Normalize-Newlines -Text $text).Split([char]10)) {
        $lineNumber++
        if ($line -match '^[ \t]*(?<fence>`{3,}|~{3,})') {
            $fence = $Matches['fence']
            $character = $fence.Substring(0, 1)
            if (-not $insideFence) {
                $insideFence = $true
                $fenceCharacter = $character
                $fenceLength = $fence.Length
            }
            elseif ($character -ceq $fenceCharacter -and $fence.Length -ge $fenceLength) {
                $insideFence = $false
                $fenceCharacter = $null
                $fenceLength = 0
            }
            continue
        }
        if ($insideFence) {
            continue
        }
        $prose = Remove-InlineCodeSpans -Line $line
        foreach ($delimiter in $legacyMathDelimiters) {
            if ($prose.IndexOf($delimiter, [System.StringComparison]::Ordinal) -ge 0) {
                Add-Error ('{0}:{1} [LEGACY_MATH_DELIMITER] GitHub非対応の数式区切り{2}を、行内は$...$、別行は$$...$$へ変更してください。' -f $repositoryPath, $lineNumber, $delimiter)
            }
        }
    }
}
Stop-IfErrors

# 禁止variantは本文だけを走査し、JSON、生成台帳、コードフェンスを除外する。
$ledgerRepositoryPath = 'book/記号と用語.md'
foreach ($file in (Get-ChildItem -LiteralPath $bookRoot -File -Filter '*.md' | Sort-Object FullName)) {
    $repositoryPath = Get-RepositoryPath -FullName $file.FullName
    if ($repositoryPath -ceq $ledgerRepositoryPath) {
        continue
    }
    $text = Read-StrictUtf8Text -Path $file.FullName -DisplayPath $repositoryPath
    if ($null -eq $text) {
        continue
    }
    $insideFence = $false
    $fenceCharacter = $null
    $lineNumber = 0
    foreach ($line in (Normalize-Newlines -Text $text).Split([char]10)) {
        $lineNumber++
        if ($line -match '^[ \t]*(?<fence>`{3,}|~{3,})') {
            $character = $Matches['fence'].Substring(0, 1)
            if (-not $insideFence) {
                $insideFence = $true
                $fenceCharacter = $character
            }
            elseif ($character -ceq $fenceCharacter) {
                $insideFence = $false
                $fenceCharacter = $null
            }
            continue
        }
        if ($insideFence) {
            continue
        }
        foreach ($rule in $forbiddenVariants) {
            foreach ($match in [regex]::Matches($line, $rule.Pattern)) {
                $allowedByException = $false
                foreach ($exception in $notation.exceptions) {
                    if (@($exception.scopePaths) -ccontains $repositoryPath -and [string]$exception.tokenOrLatex -ceq $match.Value) {
                        $allowedByException = $true
                        break
                    }
                }
                if (-not $allowedByException) {
                    Add-Error ('{0}:{1} [{2}] {3} 検出値={4}' -f $repositoryPath, $lineNumber, $rule.Code, $rule.Message, $match.Value)
                }
            }
        }
    }
}
Stop-IfErrors

$categoryLabels = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::Ordinal)
foreach ($category in $notation.categories) {
    $categoryLabels.Add([string]$category.id, [string]$category.labelJa)
}

$generatedLines = New-Object System.Collections.ArrayList
[void]$generatedLines.Add(('最終確認日: {0}' -f $notation.lastChecked))
[void]$generatedLines.Add(('出典ID: {0}' -f (@($notation.sourceIds | ForEach-Object { '`' + [string]$_ + '`' }) -join ', ')))
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## 記号表')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| ID | カテゴリ | 正準表記 | 読み | 意味 | 本文での定義 | 関連用語 |')
[void]$generatedLines.Add('|---|---|---|---|---|---|---|')
foreach ($symbol in $notation.symbols) {
    $id = Escape-MarkdownCell -Text ([string]$symbol.id)
    $category = Escape-MarkdownCell -Text $categoryLabels[[string]$symbol.categoryId]
    $latex = Escape-MarkdownCell -Text ([string]$symbol.canonicalLatex)
    $reading = Escape-MarkdownCell -Text ([string]$symbol.readingJa)
    $meaning = Escape-MarkdownCell -Text ([string]$symbol.meaningJa)
    $definedAt = Format-DefinedAt -DefinedAt $symbol.definedAt
    $related = Format-IdList -Ids @($symbol.relatedTermIds)
    [void]$generatedLines.Add(('| <a id="{0}"></a>`{1}` | {2} | ${3}$ | {4} | {5} | {6} | {7} |' -f ([string]$symbol.id).ToLowerInvariant(), $id, $category, $latex, $reading, $meaning, $definedAt, $related))
}
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## 用語集')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| ID | カテゴリ | 用語 | 読み | 定義 | 本文での定義 | 関連記号 |')
[void]$generatedLines.Add('|---|---|---|---|---|---|---|')
foreach ($term in $notation.terms) {
    $id = Escape-MarkdownCell -Text ([string]$term.id)
    $category = Escape-MarkdownCell -Text $categoryLabels[[string]$term.categoryId]
    $headword = Escape-MarkdownCell -Text ([string]$term.headwordJa)
    $reading = Escape-MarkdownCell -Text ([string]$term.readingJa)
    $definition = Escape-MarkdownCell -Text ([string]$term.definitionJa)
    $definedAt = Format-DefinedAt -DefinedAt $term.definedAt
    $related = Format-IdList -Ids @($term.relatedSymbolIds)
    [void]$generatedLines.Add(('| <a id="{0}"></a>`{1}` | {2} | {3} | {4} | {5} | {6} | {7} |' -f ([string]$term.id).ToLowerInvariant(), $id, $category, $headword, $reading, $definition, $definedAt, $related))
}
[void]$generatedLines.Add('')
[void]$generatedLines.Add('## 例外規則')
[void]$generatedLines.Add('')
[void]$generatedLines.Add('| ID | 記号・表記 | 適用範囲 | 意味 | 規則 | 局所凡例 |')
[void]$generatedLines.Add('|---|---|---|---|---|---|')
foreach ($exception in $notation.exceptions) {
    $id = Escape-MarkdownCell -Text ([string]$exception.id)
    $token = Escape-MarkdownCell -Text ([string]$exception.tokenOrLatex)
    $scope = Format-ScopePaths -Paths @($exception.scopePaths)
    $meaning = Escape-MarkdownCell -Text ([string]$exception.meaningJa)
    $ruleText = Escape-MarkdownCell -Text ([string]$exception.ruleJa)
    $legend = if ([bool]$exception.localLegendRequired) { '必要' } else { '不要' }
    [void]$generatedLines.Add(('| <a id="{0}"></a>`{1}` | ${2}$ | {3} | {4} | {5} | {6} |' -f ([string]$exception.id).ToLowerInvariant(), $id, $token, $scope, $meaning, $ruleText, $legend))
}

$generatedBody = $generatedLines -join [string][char]10
$startMarker = '<!-- BEGIN GENERATED NOTATION -->'
$endMarker = '<!-- END GENERATED NOTATION -->'

if ($PrintGeneratedBlock) {
    Write-Output $startMarker
    Write-Output $generatedBody
    Write-Output $endMarker
    Write-Host ('生成ブロックを出力しました: categories={0}, symbols={1}, terms={2}, exceptions={3}' -f $notation.categories.Count, $notation.symbols.Count, $notation.terms.Count, $notation.exceptions.Count)
    exit 0
}

if ($WriteLedger) {
    $generatedBlock = $startMarker + [string][char]10 + $generatedBody + [string][char]10 + $endMarker
    $newLedgerText = $null
    if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) {
        $newLedgerText = @(
            '# 記号と用語',
            '',
            'このページの生成範囲は [`metadata/notation.json`](../metadata/notation.json) を正本とします。本文では記号の初出時にも意味を説明し、このページは再確認と表記統一に使います。',
            '',
            $generatedBlock,
            ''
        ) -join [string][char]10
    }
    else {
        $existingLedgerText = Read-StrictUtf8Text -Path $ledgerPath -DisplayPath 'book/記号と用語.md'
        Stop-IfErrors
        $normalizedExisting = Normalize-Newlines -Text $existingLedgerText
        $startCount = [regex]::Matches($normalizedExisting, [regex]::Escape($startMarker)).Count
        $endCount = [regex]::Matches($normalizedExisting, [regex]::Escape($endMarker)).Count
        if ($startCount -ne 1 -or $endCount -ne 1) {
            Add-Error ('-WriteLedgerは既存book/記号と用語.mdの生成マーカーが開始・終了各一件の場合だけ置換できます: begin={0}, end={1}' -f $startCount, $endCount)
            Stop-IfErrors
        }
        $replacePattern = [regex]::Escape($startMarker) + '.*?' + [regex]::Escape($endMarker)
        $match = [regex]::Match($normalizedExisting, $replacePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if (-not $match.Success) {
            Add-Error '-WriteLedgerで置換できる生成ブロックがbook/記号と用語.mdにありません。'
            Stop-IfErrors
        }
        $newLedgerText = $normalizedExisting.Substring(0, $match.Index) + $generatedBlock + $normalizedExisting.Substring($match.Index + $match.Length)
    }
    try {
        $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($ledgerPath, $newLedgerText, $utf8WithoutBom)
    }
    catch {
        Add-Error ('book/記号と用語.mdを書き込めません: {0}' -f $_.Exception.Message)
        Stop-IfErrors
    }
    Write-Host ('book/記号と用語.mdの生成ブロックを更新しました: categories={0}, symbols={1}, terms={2}, exceptions={3}' -f $notation.categories.Count, $notation.symbols.Count, $notation.terms.Count, $notation.exceptions.Count)
    exit 0
}

if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) {
    Add-Error 'book/記号と用語.mdがありません。-PrintGeneratedBlockで期待ブロックを確認できます。'
}
else {
    $ledgerText = Read-StrictUtf8Text -Path $ledgerPath -DisplayPath 'book/記号と用語.md'
    if ($null -ne $ledgerText) {
        $normalizedLedger = Normalize-Newlines -Text $ledgerText
        $startCount = [regex]::Matches($normalizedLedger, [regex]::Escape($startMarker)).Count
        $endCount = [regex]::Matches($normalizedLedger, [regex]::Escape($endMarker)).Count
        if ($startCount -ne 1 -or $endCount -ne 1) {
            Add-Error ('book/記号と用語.mdの生成マーカーは開始・終了を各一件だけ置かなければなりません: begin={0}, end={1}' -f $startCount, $endCount)
        }
        else {
            $pattern = [regex]::Escape($startMarker) + '\n(?<body>.*?)\n' + [regex]::Escape($endMarker)
            $matches = [regex]::Matches($normalizedLedger, $pattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
            if ($matches.Count -ne 1) {
                Add-Error 'book/記号と用語.mdの生成マーカーはそれぞれ独立した行に正しい順序で置いてください。'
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
                    Add-Error ('book/記号と用語.mdの生成ブロックがmetadata/notation.jsonと一致しません。{0}' -f $difference)
                }
            }
        }
    }
}
Stop-IfErrors

Write-Host (
    '記号・用語検証に成功しました: categories={0}, symbols={1}, terms={2}, exceptions={3}' -f
    $notation.categories.Count, $notation.symbols.Count, $notation.terms.Count, $notation.exceptions.Count
)
exit 0
