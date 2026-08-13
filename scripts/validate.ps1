[CmdletBinding()]
param(
    [switch]$WarningsAsErrors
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
$ignoredDirectories = @(
    '.git',
    '.codex',
    '.venv',
    'node_modules',
    'vendor',
    'dist',
    'build',
    'coverage',
    'site'
)
$ignoredFiles = @(
    'codexのゴール.txt'
)
$textExtensions = @(
    '.md', '.markdown', '.mdx', '.txt',
    '.yml', '.yaml', '.json', '.toml', '.ini', '.cfg', '.conf',
    '.ps1', '.psm1', '.psd1',
    '.tex', '.bib', '.sty', '.cls',
    '.csv', '.tsv',
    '.py', '.js', '.jsx', '.ts', '.tsx',
    '.html', '.htm', '.css', '.xml', '.svg'
)
$textFileNames = @('LICENSE', 'Makefile')

$emailPattern = '(?i)(?<![\p{L}\p{N}._%+\-])[\p{L}\p{N}._%+\-]+@[\p{L}\p{N}.\-]+\.[\p{L}]{2,}'
$privacyRules = @(
    [pscustomobject]@{
        Name = 'Windows個人用絶対パス候補'
        Pattern = '(?i)(?<![\p{L}\p{N}])[A-Z]:[\\/]+Users[\\/]+[^\\/\s<>\"]+'
    },
    [pscustomobject]@{
        Name = 'macOS・Linux個人用絶対パス候補'
        Pattern = '(?i)(?<![\p{L}\p{N}])/(?:Users|home)/[A-Z0-9._-]+(?:[\\/]|$)'
    },
    [pscustomobject]@{
        Name = 'UNC絶対パス候補'
        Pattern = '(?<![\\])\\\\[A-Z0-9._-]+\\[A-Z0-9$._-]+'
    },
    [pscustomobject]@{
        Name = 'Windows絶対パス候補'
        Pattern = '(?<![\p{L}\p{N}])[A-Z]:[\\/][^\\/\s<>\":|?*]+[\\/][^\\/\s<>\":|?*]+'
    },
    [pscustomobject]@{
        Name = 'メールアドレス候補'
        Pattern = $emailPattern
    }
)

$deferredWords = @(('TO' + 'DO'), ('FIX' + 'ME'))
$deferredPattern = '(?i)(?<![A-Z0-9_])(?:' + (($deferredWords | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')(?![A-Z0-9_])'

$findings = New-Object System.Collections.ArrayList
$textCache = @{}
$anchorCache = @{}

function Get-RepositoryRelativePath {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $full = [System.IO.Path]::GetFullPath($FullName)
    if ($full.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $full.Substring($rootPrefix.Length).Replace('\', '/')
    }
    if ($full.Equals($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        return '.'
    }
    return '<repository-outside>'
}

function Test-IgnoredPath {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $relative = Get-RepositoryRelativePath -FullName $FullName
    if ($relative -eq '<repository-outside>') {
        return $true
    }
    if ($ignoredFiles -ccontains $relative) {
        return $true
    }

    $segments = $relative -split '[\\/]'
    foreach ($segment in $segments) {
        if ($ignoredDirectories -contains $segment) {
            return $true
        }
    }
    return $false
}

function Test-TextFile {
    param([Parameter(Mandatory = $true)][System.IO.FileInfo]$File)

    $extension = $File.Extension.ToLowerInvariant()
    if ($textExtensions -contains $extension) {
        return $true
    }
    return $textFileNames -contains $File.Name
}

function Add-Finding {
    param(
        [Parameter(Mandatory = $true)][ValidateSet('ERROR', 'WARN')][string]$Severity,
        [Parameter(Mandatory = $true)][string]$Code,
        [Parameter(Mandatory = $true)][string]$Path,
        [int]$Line = 0,
        [Parameter(Mandatory = $true)][string]$Message
    )

    [void]$findings.Add([pscustomobject]@{
        Severity = $Severity
        Code = $Code
        Path = $Path
        Line = $Line
        Message = $Message
    })
}

function Get-TextContent {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $key = [System.IO.Path]::GetFullPath($FullName).ToLowerInvariant()
    if ($textCache.ContainsKey($key)) {
        return $textCache[$key]
    }

    try {
        $content = [System.IO.File]::ReadAllText($FullName)
        $textCache[$key] = $content
        return $content
    }
    catch {
        $relative = Get-RepositoryRelativePath -FullName $FullName
        Add-Finding -Severity ERROR -Code 'TEXT_READ' -Path $relative -Message 'テキストとして読み取れません。文字コードまたはアクセス状態を確認してください。'
        $textCache[$key] = $null
        return $null
    }
}

function Get-SafeLinkLabel {
    param([Parameter(Mandatory = $true)][string]$Target)

    foreach ($rule in $privacyRules) {
        if ([regex]::IsMatch($Target, $rule.Pattern)) {
            return '<個人情報らしいリンク先を非表示>'
        }
    }
    if ($Target.Length -gt 120) {
        return $Target.Substring(0, 117) + '...'
    }
    return $Target
}

function ConvertTo-HeadingSlug {
    param([Parameter(Mandatory = $true)][string]$Heading)

    $value = $Heading
    $value = [regex]::Replace($value, '<[^>]+>', '')
    $value = [regex]::Replace($value, '!\[([^\]]*)\]\([^\)]*\)', '$1')
    $value = [regex]::Replace($value, '\[([^\]]+)\]\([^\)]*\)', '$1')
    $value = $value.Replace('`', '').ToLowerInvariant()
    $value = [regex]::Replace($value, '[^\p{L}\p{M}\p{N}\p{Pc}\-\s]', '')
    $value = [regex]::Replace($value.Trim(), '\s', '-')
    return $value
}

function Get-MarkdownAnchors {
    param([Parameter(Mandatory = $true)][string]$FullName)

    $key = [System.IO.Path]::GetFullPath($FullName).ToLowerInvariant()
    if ($anchorCache.ContainsKey($key)) {
        return @($anchorCache[$key])
    }

    $content = Get-TextContent -FullName $FullName
    if ($null -eq $content) {
        $anchorCache[$key] = @()
        return @()
    }

    $lines = [regex]::Split($content, '\r?\n')
    $baseSlugs = @()
    $explicitAnchors = @()
    $inFence = $false
    $fenceCharacter = ''

    for ($index = 0; $index -lt $lines.Count; $index++) {
        $line = $lines[$index]
        $fenceMatch = [regex]::Match($line, '^\s{0,3}(?<fence>`{3,}|~{3,})')
        if ($fenceMatch.Success) {
            $currentCharacter = $fenceMatch.Groups['fence'].Value.Substring(0, 1)
            if (-not $inFence) {
                $inFence = $true
                $fenceCharacter = $currentCharacter
            }
            elseif ($currentCharacter -eq $fenceCharacter) {
                $inFence = $false
                $fenceCharacter = ''
            }
            continue
        }
        if ($inFence) {
            continue
        }

        $headingMatch = [regex]::Match($line, '^\s{0,3}#{1,6}\s+(?<heading>.*?)\s*#*\s*$')
        if ($headingMatch.Success) {
            $slug = ConvertTo-HeadingSlug -Heading $headingMatch.Groups['heading'].Value
            if (-not [string]::IsNullOrWhiteSpace($slug)) {
                $baseSlugs += $slug
            }
        }
        elseif (($index + 1) -lt $lines.Count -and $line.Trim().Length -gt 0 -and $lines[$index + 1] -match '^\s*(?:=+|-+)\s*$') {
            $slug = ConvertTo-HeadingSlug -Heading $line.Trim()
            if (-not [string]::IsNullOrWhiteSpace($slug)) {
                $baseSlugs += $slug
            }
        }

        foreach ($idMatch in [regex]::Matches($line, '(?i)\b(?:id|name)\s*=\s*["''](?<id>[^"'']+)["'']')) {
            $explicitAnchors += $idMatch.Groups['id'].Value
        }
    }

    $seen = @{}
    $anchors = @()
    foreach ($baseSlug in $baseSlugs) {
        if ($seen.ContainsKey($baseSlug)) {
            $seen[$baseSlug] = [int]$seen[$baseSlug] + 1
            $anchors += $baseSlug + '-' + $seen[$baseSlug]
        }
        else {
            $seen[$baseSlug] = 0
            $anchors += $baseSlug
        }
    }
    $anchors += $explicitAnchors
    $anchorCache[$key] = @($anchors)
    return @($anchors)
}

function Get-MarkdownTarget {
    param([Parameter(Mandatory = $true)][string]$RawTarget)

    $raw = $RawTarget.Trim()
    if ($raw.StartsWith('<')) {
        $closing = $raw.IndexOf('>')
        if ($closing -gt 0) {
            return $raw.Substring(1, $closing - 1)
        }
    }

    $tokenMatch = [regex]::Match($raw, '^(?<target>(?:\\.|[^\s])+)(?:\s+.*)?$')
    if ($tokenMatch.Success) {
        return $tokenMatch.Groups['target'].Value.Replace('\ ', ' ')
    }
    return $raw
}

function Test-MarkdownTarget {
    param(
        [Parameter(Mandatory = $true)][System.IO.FileInfo]$SourceFile,
        [Parameter(Mandatory = $true)][string]$Target,
        [Parameter(Mandatory = $true)][int]$LineNumber
    )

    if ([string]::IsNullOrWhiteSpace($Target)) {
        return
    }
    if ($Target.StartsWith('//')) {
        return
    }
    if ($Target -match '^[A-Za-z][A-Za-z0-9+.-]*:') {
        return
    }

    $targetWithoutQuery = $Target
    $queryIndex = $targetWithoutQuery.IndexOf('?')
    $fragmentIndex = $targetWithoutQuery.IndexOf('#')
    if ($queryIndex -ge 0 -and ($fragmentIndex -lt 0 -or $queryIndex -lt $fragmentIndex)) {
        if ($fragmentIndex -ge 0) {
            $targetWithoutQuery = $targetWithoutQuery.Substring(0, $queryIndex) + $targetWithoutQuery.Substring($fragmentIndex)
        }
        else {
            $targetWithoutQuery = $targetWithoutQuery.Substring(0, $queryIndex)
        }
    }

    $pathPart = $targetWithoutQuery
    $fragment = ''
    $hashIndex = $targetWithoutQuery.IndexOf('#')
    if ($hashIndex -ge 0) {
        $pathPart = $targetWithoutQuery.Substring(0, $hashIndex)
        $fragment = $targetWithoutQuery.Substring($hashIndex + 1)
    }

    try {
        $pathPart = [System.Uri]::UnescapeDataString($pathPart).Replace('/', [System.IO.Path]::DirectorySeparatorChar)
        $fragment = [System.Uri]::UnescapeDataString($fragment)
    }
    catch {
        $sourceRelative = Get-RepositoryRelativePath -FullName $SourceFile.FullName
        Add-Finding -Severity ERROR -Code 'LINK_ESCAPE' -Path $sourceRelative -Line $LineNumber -Message '内部リンクのURLエスケープを解釈できません。'
        return
    }

    if ([string]::IsNullOrWhiteSpace($pathPart)) {
        $resolved = $SourceFile.FullName
    }
    else {
        try {
            if ($pathPart.StartsWith([System.IO.Path]::DirectorySeparatorChar)) {
                $candidate = Join-Path $root $pathPart.TrimStart([char[]]@('\', '/'))
            }
            else {
                $candidate = Join-Path $SourceFile.DirectoryName $pathPart
            }
            $resolved = [System.IO.Path]::GetFullPath($candidate)
        }
        catch {
            $sourceRelative = Get-RepositoryRelativePath -FullName $SourceFile.FullName
            Add-Finding -Severity ERROR -Code 'LINK_PATH' -Path $sourceRelative -Line $LineNumber -Message '内部リンクのパスを解釈できません。'
            return
        }
    }

    $sourceRelative = Get-RepositoryRelativePath -FullName $SourceFile.FullName
    $insideRoot = $resolved.Equals($root, [System.StringComparison]::OrdinalIgnoreCase) -or $resolved.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    if (-not $insideRoot) {
        Add-Finding -Severity ERROR -Code 'LINK_OUTSIDE' -Path $sourceRelative -Line $LineNumber -Message 'リポジトリ外を指すローカルリンクです。'
        return
    }

    if (-not (Test-Path -LiteralPath $resolved)) {
        $safeTarget = Get-SafeLinkLabel -Target $Target
        Add-Finding -Severity ERROR -Code 'LINK_MISSING' -Path $sourceRelative -Line $LineNumber -Message ("内部リンク先が存在しません: {0}" -f $safeTarget)
        return
    }

    if (-not [string]::IsNullOrWhiteSpace($fragment) -and [System.IO.File]::Exists($resolved)) {
        $extension = [System.IO.Path]::GetExtension($resolved).ToLowerInvariant()
        if ($extension -eq '.md' -or $extension -eq '.markdown' -or $extension -eq '.mdx') {
            $anchors = @(Get-MarkdownAnchors -FullName $resolved)
            $anchorFound = $false
            foreach ($anchor in $anchors) {
                if ($anchor.Equals($fragment, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $anchorFound = $true
                    break
                }
            }
            if (-not $anchorFound) {
                Add-Finding -Severity ERROR -Code 'ANCHOR_MISSING' -Path $sourceRelative -Line $LineNumber -Message 'Markdownリンクの見出しアンカーが存在しません。'
            }
        }
    }
}

function Test-MarkdownMathDelimiterSpacing {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Line
    )

    if ([string]::IsNullOrEmpty($Line) -or [regex]::IsMatch($Line, '^(?: {4}|\t)')) {
        return $false
    }

    # Markdownのコードスパンだけをマスクする。開始と同じ長さの
    # バッククォート列がある場合に限ってコードスパンとして扱う。
    $codeMask = [bool[]]::new($Line.Length)
    $index = 0
    while ($index -lt $Line.Length) {
        if ([int]$Line[$index] -ne 96) {
            $index++
            continue
        }

        $openingLength = 1
        while (($index + $openingLength) -lt $Line.Length -and [int]$Line[$index + $openingLength] -eq 96) {
            $openingLength++
        }

        $closingStart = -1
        $probe = $index + $openingLength
        while ($probe -lt $Line.Length) {
            if ([int]$Line[$probe] -ne 96) {
                $probe++
                continue
            }

            $candidateLength = 1
            while (($probe + $candidateLength) -lt $Line.Length -and [int]$Line[$probe + $candidateLength] -eq 96) {
                $candidateLength++
            }
            if ($candidateLength -eq $openingLength) {
                $closingStart = $probe
                break
            }
            $probe += $candidateLength
        }

        if ($closingStart -lt 0) {
            $index += $openingLength
            continue
        }

        $closingEnd = $closingStart + $openingLength
        for ($maskIndex = $index; $maskIndex -lt $closingEnd; $maskIndex++) {
            $codeMask[$maskIndex] = $true
        }
        $index = $closingEnd
    }

    for ($index = 0; $index -lt ($Line.Length - 1); $index++) {
        if ($codeMask[$index] -or [int]$Line[$index] -ne 0x3002 -or [int]$Line[$index + 1] -ne 36 -or $codeMask[$index + 1]) {
            continue
        }

        $openingDollar = $index + 1
        if (($openingDollar + 1) -lt $Line.Length -and [int]$Line[$openingDollar + 1] -eq 36 -and -not $codeMask[$openingDollar + 1]) {
            return $true
        }

        # 単独の$は、同じ行の後ろに未エスケープの閉じ$がある場合だけ
        # 数式開始記号と判定する。通貨などのリテラルを誤検出しない。
        for ($probe = $openingDollar + 1; $probe -lt $Line.Length; $probe++) {
            if ($codeMask[$probe] -or [int]$Line[$probe] -ne 36) {
                continue
            }
            if (($probe + 1) -lt $Line.Length -and [int]$Line[$probe + 1] -eq 36 -and -not $codeMask[$probe + 1]) {
                $probe++
                continue
            }
            if ($probe -gt 0 -and [int]$Line[$probe - 1] -eq 36 -and -not $codeMask[$probe - 1]) {
                continue
            }

            $backslashCount = 0
            for ($escapeIndex = $probe - 1; $escapeIndex -ge 0 -and [int]$Line[$escapeIndex] -eq 92; $escapeIndex--) {
                $backslashCount++
            }
            if (($backslashCount % 2) -eq 0) {
                return $true
            }
        }
    }

    return $false
}

function Test-MarkdownLinks {
    param([Parameter(Mandatory = $true)][System.IO.FileInfo]$File)

    $content = Get-TextContent -FullName $File.FullName
    if ($null -eq $content) {
        return
    }

    $lines = [regex]::Split($content, '\r?\n')
    $inFence = $false
    $fenceCharacter = ''

    for ($index = 0; $index -lt $lines.Count; $index++) {
        $line = $lines[$index]
        $lineNumber = $index + 1
        $fenceMatch = [regex]::Match($line, '^\s{0,3}(?<fence>`{3,}|~{3,})')
        if ($fenceMatch.Success) {
            $currentCharacter = $fenceMatch.Groups['fence'].Value.Substring(0, 1)
            if (-not $inFence) {
                $inFence = $true
                $fenceCharacter = $currentCharacter
            }
            elseif ($currentCharacter -eq $fenceCharacter) {
                $inFence = $false
                $fenceCharacter = ''
            }
            continue
        }
        if ($inFence) {
            continue
        }

        foreach ($linkMatch in [regex]::Matches($line, '!?\[[^\]]*\]\((?<target>[^)\r\n]+)\)')) {
            $target = Get-MarkdownTarget -RawTarget $linkMatch.Groups['target'].Value
            Test-MarkdownTarget -SourceFile $File -Target $target -LineNumber $lineNumber
        }

        $referenceMatch = [regex]::Match($line, '^\s*\[(?!\^)[^\]]+\]:\s*(?<target><[^>]+>|\S+)')
        if ($referenceMatch.Success) {
            $target = Get-MarkdownTarget -RawTarget $referenceMatch.Groups['target'].Value
            Test-MarkdownTarget -SourceFile $File -Target $target -LineNumber $lineNumber
        }
    }
}

Write-Host ("検証対象: {0}" -f $root)

$files = @(
    Get-ChildItem -LiteralPath $root -Recurse -Force -File |
        Where-Object { -not (Test-IgnoredPath -FullName $_.FullName) } |
        Sort-Object FullName
)

foreach ($file in $files) {
    $relative = Get-RepositoryRelativePath -FullName $file.FullName
    if ($file.Length -eq 0) {
        Add-Finding -Severity ERROR -Code 'EMPTY_FILE' -Path $relative -Message '空ファイルです。内容を追加するか、不要なら削除してください。'
    }

    if (-not (Test-TextFile -File $file)) {
        continue
    }

    $content = Get-TextContent -FullName $file.FullName
    if ($null -eq $content) {
        continue
    }
    $lines = [regex]::Split($content, '\r?\n')
    $isMarkdown = $file.Extension.ToLowerInvariant() -in @('.md', '.markdown', '.mdx')
    $inMarkdownFence = $false
    $markdownFenceCharacter = ''
    $markdownFenceLength = 0

    for ($index = 0; $index -lt $lines.Count; $index++) {
        $line = $lines[$index]
        $lineNumber = $index + 1

        if ([regex]::IsMatch($line, $deferredPattern)) {
            Add-Finding -Severity WARN -Code 'DEFERRED_MARKER' -Path $relative -Line $lineNumber -Message '保留作業を表すマーカー候補があります。追跡可能なバックログ項目か確認してください。'
        }

        foreach ($rule in $privacyRules) {
            if ([regex]::IsMatch($line, $rule.Pattern)) {
                Add-Finding -Severity WARN -Code 'PRIVACY_CANDIDATE' -Path $relative -Line $lineNumber -Message ($rule.Name + 'です。値はログへ表示していません。文脈を目視確認してください。')
                break
            }
        }

        if ($isMarkdown) {
            if ($inMarkdownFence) {
                $closingFencePattern = '^ {0,3}' + [regex]::Escape($markdownFenceCharacter) + '{' + $markdownFenceLength + ',}[ \t]*$'
                if ([regex]::IsMatch($line, $closingFencePattern)) {
                    $inMarkdownFence = $false
                    $markdownFenceCharacter = ''
                    $markdownFenceLength = 0
                }
                continue
            }

            $fenceMatch = [regex]::Match($line, '^ {0,3}(?<fence>`{3,}|~{3,})')
            if ($fenceMatch.Success) {
                $inMarkdownFence = $true
                $markdownFenceCharacter = $fenceMatch.Groups['fence'].Value.Substring(0, 1)
                $markdownFenceLength = $fenceMatch.Groups['fence'].Value.Length
            }
            elseif (Test-MarkdownMathDelimiterSpacing -Line $line) {
                Add-Finding -Severity ERROR -Code 'MATH_DELIMITER_SPACING' -Path $relative -Line $lineNumber -Message '句点の直後に数式開始の$があります。「。 $」のように半角スペースを入れてください。'
            }
        }
    }

    if ($isMarkdown) {
        Test-MarkdownLinks -File $file
    }
}

$dependencyManifest = Join-Path $root 'metadata\dependencies.json'
$dependencyValidator = Join-Path $root 'scripts\validate_dependencies.ps1'
if ((Test-Path -LiteralPath $dependencyManifest -PathType Leaf) -and -not (Test-Path -LiteralPath $dependencyValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'DEPENDENCY_VALIDATOR_MISSING' -Path 'scripts/validate_dependencies.ps1' -Message '依存関係JSONはありますが、専用検証スクリプトがありません。'
}
elseif (Test-Path -LiteralPath $dependencyValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dependencyValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'DEPENDENCY_GRAPH' -Path 'metadata/dependencies.json' -Message '依存関係の循環・到達可能性・目次順の検証に失敗しました。直前の詳細を確認してください。'
    }
}

$coverageManifest = Join-Path $root 'metadata\coverage.json'
$coverageValidator = Join-Path $root 'scripts\validate_coverage.ps1'
if ((Test-Path -LiteralPath $coverageManifest -PathType Leaf) -and -not (Test-Path -LiteralPath $coverageValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'COVERAGE_VALIDATOR_MISSING' -Path 'scripts/validate_coverage.ps1' -Message '網羅性JSONはありますが、専用検証スクリプトがありません。'
}
elseif (Test-Path -LiteralPath $coverageValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $coverageValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'COVERAGE_LEDGER' -Path 'metadata/coverage.json' -Message 'MSC・教育領域・章・バックログ・人間向け台帳の整合性検証に失敗しました。直前の詳細を確認してください。'
    }
}

$researchCardsManifest = Join-Path $root 'metadata\research-cards.json'
$researchCardsValidator = Join-Path $root 'scripts\validate_research_cards.ps1'
$researchCardsLedger = Join-Path $root 'RESEARCH_CARDS.md'
if (-not (Test-Path -LiteralPath $researchCardsManifest -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RESEARCH_CARDS_MANIFEST_MISSING' -Path 'metadata/research-cards.json' -Message '研究カードと調査プロトコルの機械可読な正本がありません。'
}
if (-not (Test-Path -LiteralPath $researchCardsValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RESEARCH_CARDS_VALIDATOR_MISSING' -Path 'scripts/validate_research_cards.ps1' -Message '研究カードの専用検証スクリプトがありません。'
}
if (-not (Test-Path -LiteralPath $researchCardsLedger -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RESEARCH_CARDS_LEDGER_MISSING' -Path 'RESEARCH_CARDS.md' -Message '人間向け研究カード台帳がありません。'
}
if (Test-Path -LiteralPath $researchCardsValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $researchCardsValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'RESEARCH_CARDS_LEDGER' -Path 'metadata/research-cards.json' -Message '研究カード・検索試行・資料・カバレッジ・再確認一覧・生成台帳の整合性検証に失敗しました。直前の詳細を確認してください。'
    }
}

$taskSelectionManifest = Join-Path $root 'metadata\task-selection.json'
$taskSelectionValidator = Join-Path $root 'scripts\validate_task_selection.ps1'
$taskSelectionLedger = Join-Path $root 'TASK_SELECTION.md'
if (-not (Test-Path -LiteralPath $taskSelectionManifest -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'TASK_SELECTION_MANIFEST_MISSING' -Path 'metadata/task-selection.json' -Message 'タスク選択規則の機械可読な正本がありません。'
}
if (-not (Test-Path -LiteralPath $taskSelectionValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'TASK_SELECTION_VALIDATOR_MISSING' -Path 'scripts/validate_task_selection.ps1' -Message 'タスク選択規則の専用検証スクリプトがありません。'
}
if (-not (Test-Path -LiteralPath $taskSelectionLedger -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'TASK_SELECTION_LEDGER_MISSING' -Path 'TASK_SELECTION.md' -Message '人間向けタスク選択台帳がありません。'
}
if (Test-Path -LiteralPath $taskSelectionValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $taskSelectionValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'TASK_SELECTION_LEDGER' -Path 'metadata/task-selection.json' -Message 'バックログ・選択履歴・研究更新周期・検証例・人間向け台帳の整合性検証に失敗しました。直前の詳細を確認してください。'
    }
}

$rightsManifest = Join-Path $root 'metadata\rights.json'
$rightsValidator = Join-Path $root 'scripts\validate_rights.ps1'
$rightsLedger = Join-Path $root 'RIGHTS.md'
if (-not (Test-Path -LiteralPath $rightsManifest -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RIGHTS_MANIFEST_MISSING' -Path 'metadata/rights.json' -Message '権利正本JSONがありません。'
}
if (-not (Test-Path -LiteralPath $rightsValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RIGHTS_VALIDATOR_MISSING' -Path 'scripts/validate_rights.ps1' -Message '専用の権利検証スクリプトがありません。'
}
if (-not (Test-Path -LiteralPath $rightsLedger -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'RIGHTS_LEDGER_MISSING' -Path 'RIGHTS.md' -Message '人間向け権利台帳がありません。'
}
if (Test-Path -LiteralPath $rightsValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $rightsValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'RIGHTS_LEDGER' -Path 'metadata/rights.json' -Message '全公開ファイル・第三者素材・問題・引用候補・図版・公開分離の検証に失敗しました。直前の詳細を確認してください。'
    }
}

$notationManifest = Join-Path $root 'metadata\notation.json'
$notationValidator = Join-Path $root 'scripts\validate_notation.ps1'
if ((Test-Path -LiteralPath $notationManifest -PathType Leaf) -and -not (Test-Path -LiteralPath $notationValidator -PathType Leaf)) {
    Add-Finding -Severity ERROR -Code 'NOTATION_VALIDATOR_MISSING' -Path 'scripts/validate_notation.ps1' -Message '記号・用語JSONはありますが、専用検証スクリプトがありません。'
}
elseif (Test-Path -LiteralPath $notationValidator -PathType Leaf) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $notationValidator
    if ($LASTEXITCODE -ne 0) {
        Add-Finding -Severity ERROR -Code 'NOTATION_LEDGER' -Path 'metadata/notation.json' -Message '記号・用語・例外規則と人間向け正本の整合性検証に失敗しました。直前の詳細を確認してください。'
    }
}

$sortedFindings = @($findings | Sort-Object @{ Expression = { if ($_.Severity -eq 'ERROR') { 0 } else { 1 } } }, Path, Line, Code)
foreach ($finding in $sortedFindings) {
    $location = $finding.Path
    if ($finding.Line -gt 0) {
        $location += ':' + $finding.Line
    }
    Write-Host ("[{0}] {1} {2} - {3}" -f $finding.Severity, $finding.Code, $location, $finding.Message)
}

$errorCount = @($findings | Where-Object { $_.Severity -eq 'ERROR' }).Count
$warningCount = @($findings | Where-Object { $_.Severity -eq 'WARN' }).Count

Write-Host ("集計: error={0}, warning={1}, files={2}" -f $errorCount, $warningCount, $files.Count)
if ($warningCount -gt 0) {
    Write-Host '警告は候補検出であり、誤検知の可能性があります。値はログへ出していません。該当ファイルと行をローカルで確認し、個人情報であれば一般化または削除してください。'
    Write-Host 'この検査は、氏名、住所、画像メタデータなどを完全には検出できません。公開前に差分を目視確認してください。'
}

if ($errorCount -gt 0 -or ($WarningsAsErrors -and $warningCount -gt 0)) {
    if ($WarningsAsErrors -and $warningCount -gt 0 -and $errorCount -eq 0) {
        Write-Host 'WarningsAsErrorsが指定されたため、警告候補を失敗として終了します。'
    }
    exit 1
}

Write-Host '検証に成功しました。'
exit 0
