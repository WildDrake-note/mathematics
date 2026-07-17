[CmdletBinding()]
param(
    [switch]$PrintGeneratedBlock,
    [switch]$WriteLedger
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$lf = [string][char]10
$crlf = ([string][char]13) + ([string][char]10)

try {
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $script:OutputEncoding = New-Object System.Text.UTF8Encoding($false)
}
catch {
    # エンコーディングを変更できないホストでも検証を続ける。
}

$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$manifestPath = Join-Path $root 'metadata\rights.json'
$ledgerPath = Join-Path $root 'RIGHTS.md'
$sourcesPath = Join-Path $root 'SOURCES.md'
$backlogPath = Join-Path $root 'BACKLOG.md'
$licensePath = Join-Path $root 'LICENSE.md'
$readmePath = Join-Path $root 'README.md'
$contributingPath = Join-Path $root 'CONTRIBUTING.md'
$pullRequestTemplatePath = Join-Path $root '.github\pull_request_template.md'
$gitignorePath = Join-Path $root '.gitignore'
$strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$errors = New-Object System.Collections.ArrayList

if ($PrintGeneratedBlock -and $WriteLedger) {
    Write-Host '[ERROR] -PrintGeneratedBlockと-WriteLedgerは同時に指定できません。'
    exit 1
}

function Add-Error {
    param([Parameter(Mandatory = $true)][string]$Message)
    [void]$errors.Add($Message)
}

function Has-Property {
    param(
        [Parameter(Mandatory = $true)][AllowNull()]$Object,
        [Parameter(Mandatory = $true)][string]$Name
    )
    if ($null -eq $Object) {
        return $false
    }
    return @($Object.PSObject.Properties.Name) -ccontains $Name
}

function Test-ObjectShape {
    param(
        [AllowNull()]$Object,
        [Parameter(Mandatory = $true)][string]$Context,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Required,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Allowed
    )
    if ($null -eq $Object -or $null -eq $Object.PSObject) {
        Add-Error ($Context + 'はJSON objectでなければなりません。')
        return $false
    }
    $ok = $true
    $names = @($Object.PSObject.Properties.Name)
    foreach ($name in $Required) {
        if ($names -cnotcontains $name) {
            Add-Error ('{0}に必須プロパティがありません: {1}' -f $Context, $name)
            $ok = $false
        }
    }
    foreach ($name in $names) {
        if ($Allowed -cnotcontains $name) {
            Add-Error ('{0}に未知のプロパティがあります: {1}' -f $Context, $name)
            $ok = $false
        }
    }
    return $ok
}

function Stop-OnErrors {
    if ($errors.Count -eq 0) {
        return
    }
    foreach ($message in $errors) {
        Write-Host ('[ERROR] ' + $message)
    }
    Write-Host ('権利台帳検証に失敗しました: error={0}' -f $errors.Count)
    exit 1
}

function Test-HttpsUri {
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory = $true)][string]$Context
    )
    if (-not (Require-Text -Value $Value -Context $Context)) {
        return $false
    }
    $uri = $null
    if (-not [Uri]::TryCreate([string]$Value, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -cne 'https') {
        Add-Error ($Context + 'はhttpsの絶対URLでなければなりません。')
        return $false
    }
    return $true
}

function Read-Utf8 {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$DisplayPath
    )
    try {
        return [System.IO.File]::ReadAllText($Path, $strictUtf8)
    }
    catch {
        Add-Error ('{0}をUTF-8として読めません: {1}' -f $DisplayPath, $_.Exception.Message)
        return $null
    }
}

function Require-Text {
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory = $true)][string]$Context
    )
    if (-not ($Value -is [string]) -or [string]::IsNullOrWhiteSpace([string]$Value)) {
        Add-Error ($Context + 'は空でない文字列でなければなりません。')
        return $false
    }
    return $true
}

function Test-RepoPath {
    param(
        [AllowNull()]$Value,
        [Parameter(Mandatory = $true)][string]$Context
    )
    if (-not (Require-Text -Value $Value -Context $Context)) {
        return $false
    }
    $path = [string]$Value
    if ([System.IO.Path]::IsPathRooted($path) -or $path.StartsWith('/') -or $path.Contains('\')) {
        Add-Error ($Context + 'はスラッシュ区切りの相対パスでなければなりません: ' + $path)
        return $false
    }
    if (@($path.Split('/')) -contains '..') {
        Add-Error ($Context + 'に..を含められません: ' + $path)
        return $false
    }
    if ($path -match '[\x00-\x1F\x7F]') {
        Add-Error ($Context + 'に制御文字を含められません。')
        return $false
    }
    if ($path.Normalize([Text.NormalizationForm]::FormC) -cne $path) {
        Add-Error ($Context + 'はUnicode NFCでなければなりません: ' + $path)
        return $false
    }
    return $true
}

function Compare-Sets {
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Expected,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$Actual,
        [Parameter(Mandatory = $true)][string]$MissingLabel,
        [Parameter(Mandatory = $true)][string]$ExtraLabel
    )
    foreach ($value in @($Expected | Where-Object { @($Actual) -cnotcontains $_ } | Sort-Object -Unique)) {
        Add-Error ($MissingLabel + ': ' + $value)
    }
    foreach ($value in @($Actual | Where-Object { @($Expected) -cnotcontains $_ } | Sort-Object -Unique)) {
        Add-Error ($ExtraLabel + ': ' + $value)
    }
}

function Get-PublicFiles {
    Push-Location $root
    try {
        $output = @(& git -c core.quotepath=false ls-files --cached --others --exclude-standard)
        if ($LASTEXITCODE -ne 0) {
            Add-Error 'git ls-filesの実行に失敗しました。'
            return @()
        }
        return @($output | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ -ne '' } | Sort-Object -CaseSensitive -Unique)
    }
    finally {
        Pop-Location
    }
}

function Get-BlobOid {
    param([Parameter(Mandatory = $true)][string]$RelativePath)
    Push-Location $root
    try {
        $result = [string](& git hash-object ('--path=' + $RelativePath) -- $RelativePath)
        if ($LASTEXITCODE -ne 0) {
            return $null
        }
        return $result.Trim()
    }
    finally {
        Pop-Location
    }
}

function Table-Text {
    param([AllowNull()]$Value)
    if ($null -eq $Value) {
        return ''
    }
    return ([string]$Value).Replace('|', '\|').Replace([string][char]13, '').Replace([string][char]10, '<br>')
}

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    Write-Host '[ERROR] metadata/rights.jsonがありません。'
    exit 1
}

$manifestText = Read-Utf8 -Path $manifestPath -DisplayPath 'metadata/rights.json'
if ($null -eq $manifestText) {
    Write-Host '[ERROR] 権利正本を読み込めません。'
    exit 1
}

try {
    $rights = $manifestText | ConvertFrom-Json
}
catch {
    Write-Host ('[ERROR] metadata/rights.jsonが正しいJSONではありません: {0}' -f $_.Exception.Message)
    exit 1
}

$topFields = @(
    'schemaVersion', 'ledgerPath', 'lastChecked', 'publication', 'provenanceReview', 'rightsClasses', 'baseGroups',
    'embeddedUses', 'restrictedSourceReviews', 'problemSetReview', 'blockquoteReviews', 'assetReview', 'externalLinkReviews',
    'contentVerificationExceptions', 'fileBlobOids', 'unresolvedCandidates'
)
[void](Test-ObjectShape -Object $rights -Context 'root' -Required $topFields -Allowed $topFields)
Stop-OnErrors

if ($rights.schemaVersion -ne 1) {
    Add-Error 'schemaVersionは1でなければなりません。'
}
if ($rights.ledgerPath -cne 'RIGHTS.md') {
    Add-Error 'ledgerPathはRIGHTS.mdでなければなりません。'
}
$parsedDate = [datetime]::MinValue
if (-not [datetime]::TryParseExact(
    [string]$rights.lastChecked,
    'yyyy-MM-dd',
    [Globalization.CultureInfo]::InvariantCulture,
    [Globalization.DateTimeStyles]::None,
    [ref]$parsedDate
)) {
    Add-Error 'lastCheckedはYYYY-MM-DD形式でなければなりません。'
}

$requiredClasses = @('original', 'quotation', 'permission', 'needs-review')
$classIds = @()
$classLabels = @{}
foreach ($entry in @($rights.rightsClasses)) {
    if (-not (Test-ObjectShape -Object $entry -Context 'rightsClasses[]' -Required @('id', 'labelJa', 'definitionJa') -Allowed @('id', 'labelJa', 'definitionJa'))) {
        continue
    }
    $id = [string]$entry.id
    if ($classIds -ccontains $id) {
        Add-Error ('rightsClassesのidが重複しています: ' + $id)
    }
    $classIds += $id
    $classLabels[$id] = [string]$entry.labelJa
    [void](Require-Text -Value $entry.definitionJa -Context ('rightsClasses.' + $id + '.definitionJa'))
}
Stop-OnErrors
Compare-Sets -Expected $requiredClasses -Actual $classIds -MissingLabel 'rightsClassesに不足' -ExtraLabel 'rightsClassesに未知の値'

$publication = $rights.publication
[void](Test-ObjectShape -Object $publication -Context 'publication' -Required @(
    'allTrackedFilesPublic', 'unresolvedTrackedPolicy', 'outboundLicense', 'licenseTaskId', 'quarantineRoot', 'quarantineGitignoreRule'
) -Allowed @(
    'allTrackedFilesPublic', 'unresolvedTrackedPolicy', 'outboundLicense', 'licenseTaskId', 'quarantineRoot', 'quarantineGitignoreRule'
))
Stop-OnErrors
if ($publication.allTrackedFilesPublic -ne $true -or $publication.unresolvedTrackedPolicy -cne 'forbid') {
    Add-Error '全追跡ファイルを公開対象とし、要確認素材の追跡を禁止しなければなりません。'
}
if ($publication.outboundLicense -cne 'MIT' -or $publication.licenseTaskId -cne 'LEGAL-001') {
    Add-Error '独自部分の全体ライセンスはMITで、決定記録はLEGAL-001でなければなりません。'
}
if ($publication.quarantineRoot -cne 'quarantine/' -or $publication.quarantineGitignoreRule -cne '/quarantine/') {
    Add-Error 'quarantineの規約が正本と一致しません。'
}

$provenance = $rights.provenanceReview
[void](Test-ObjectShape -Object $provenance -Context 'provenanceReview' -Required @(
    'introductionCommits', 'thirdPartyFileImportsFound', 'findingJa', 'limitationJa'
) -Allowed @(
    'introductionCommits', 'thirdPartyFileImportsFound', 'findingJa', 'limitationJa'
))
Stop-OnErrors
if ($provenance.thirdPartyFileImportsFound -ne $false) {
    Add-Error '既存ファイルに第三者ファイル取込みがないことを確認できていません。'
}
foreach ($name in @('findingJa', 'limitationJa')) {
    if (-not (Has-Property -Object $provenance -Name $name)) {
        Add-Error ('provenanceReviewに必須プロパティがありません: ' + $name)
    }
    else {
        [void](Require-Text -Value $provenance.$name -Context ('provenanceReview.' + $name))
    }
}
Push-Location $root
try {
    foreach ($commit in @($provenance.introductionCommits)) {
        & git cat-file -e ([string]$commit + '^{commit}') 2>$null
        if ($LASTEXITCODE -ne 0) {
            Add-Error ('provenanceReviewの導入コミットが存在しません: ' + [string]$commit)
        }
    }
}
finally {
    Pop-Location
}

$sourcesText = Read-Utf8 -Path $sourcesPath -DisplayPath 'SOURCES.md'
$sourceIds = @()
if ($null -ne $sourcesText) {
    $sourceIds = @([regex]::Matches($sourcesText, '(?m)^#### (SRC-[A-Z0-9-]+)\s*$') | ForEach-Object { $_.Groups[1].Value })
    foreach ($duplicate in @($sourceIds | Group-Object | Where-Object { $_.Count -gt 1 })) {
        Add-Error ('SOURCES.mdに出典IDが重複しています: ' + $duplicate.Name)
    }
}

$publicFiles = @(Get-PublicFiles)
if ($publicFiles.Count -eq 0) {
    Add-Error '公開対象ファイルを取得できません。'
}
$bookConfigPath = Join-Path $root 'book.toml'
$bookConfigText = Read-Utf8 -Path $bookConfigPath -DisplayPath 'book.toml'
if ($null -ne $bookConfigText) {
    $bookConfigSchema = @{
        'book' = @('title', 'description', 'language', 'multilingual', 'src')
        'build' = @('build-dir', 'create-missing')
        'output.html' = @('mathjax-support', 'git-repository-url', 'edit-url-template')
    }
    $bookConfigSections = @()
    $bookConfigKeys = @{}
    $bookConfigValues = @{}
    $currentBookSection = $null
    $bookConfigLineNumber = 0
    foreach ($rawLine in @($bookConfigText -split '\r?\n')) {
        $bookConfigLineNumber++
        $lineText = ([string]$rawLine).Trim()
        if ($lineText -eq '' -or $lineText.StartsWith('#')) { continue }
        if ($lineText -match '^\[([a-z][a-z0-9-]*(?:\.[a-z][a-z0-9-]*)*)\]$') {
            $sectionName = [string]$matches[1]
            if (@($bookConfigSchema.Keys) -cnotcontains $sectionName) {
                Add-Error ('book.tomlに未許可のtableがあります: ' + $sectionName)
                $currentBookSection = $null
                continue
            }
            if ($bookConfigSections -ccontains $sectionName) {
                Add-Error ('book.tomlのtableが重複しています: ' + $sectionName)
            }
            else {
                $bookConfigSections += $sectionName
                $bookConfigKeys[$sectionName] = @()
            }
            $currentBookSection = $sectionName
            continue
        }
        if ([string]::IsNullOrWhiteSpace([string]$currentBookSection)) {
            Add-Error ('book.tomlのtable外または未許可table内に設定があります: line=' + $bookConfigLineNumber)
            continue
        }
        if ($lineText -notmatch '^([a-z][a-z0-9-]*)\s*=\s*(.+)$') {
            Add-Error ('book.tomlのkey/value構文はv1の許可範囲外です: line=' + $bookConfigLineNumber)
            continue
        }
        $keyName = [string]$matches[1]
        $rawValue = [string]$matches[2]
        if (@($bookConfigSchema[$currentBookSection]) -cnotcontains $keyName) {
            Add-Error ('book.tomlに未許可のkeyがあります: {0}.{1}' -f $currentBookSection, $keyName)
            continue
        }
        if (@($bookConfigKeys[$currentBookSection]) -ccontains $keyName) {
            Add-Error ('book.tomlのkeyが重複しています: {0}.{1}' -f $currentBookSection, $keyName)
            continue
        }
        $bookConfigKeys[$currentBookSection] = @($bookConfigKeys[$currentBookSection]) + $keyName
        $bookConfigValues[$currentBookSection + '.' + $keyName] = $rawValue
    }
    Compare-Sets -Expected @($bookConfigSchema.Keys | ForEach-Object { [string]$_ }) -Actual $bookConfigSections -MissingLabel 'book.tomlに不足するtable' -ExtraLabel 'book.tomlに未知のtable'
    foreach ($sectionName in @($bookConfigSchema.Keys)) {
        $actualKeys = if ($bookConfigKeys.ContainsKey($sectionName)) { @($bookConfigKeys[$sectionName]) } else { @() }
        Compare-Sets -Expected @($bookConfigSchema[$sectionName]) -Actual $actualKeys -MissingLabel ('book.tomlに不足するkey (' + $sectionName + ')') -ExtraLabel ('book.tomlに未知のkey (' + $sectionName + ')')
    }
    if (-not $bookConfigValues.ContainsKey('book.src') -or [string]$bookConfigValues['book.src'] -notmatch '^["'']book["'']$') {
        Add-Error 'book.tomlのbook.srcはv1ではbook固定でなければなりません。'
    }
}
$forbiddenBookExtensions = @('.css', '.scss', '.sass', '.less', '.html', '.htm', '.xhtml', '.hbs', '.js', '.mjs', '.cjs', '.jsx', '.tsx')
foreach ($path in $publicFiles) {
    if ($path.StartsWith('theme/', [StringComparison]::OrdinalIgnoreCase)) {
        Add-Error ('mdBookのカスタムthemeはv1で公開できません: ' + $path)
    }
    if ($path.StartsWith('book/', [StringComparison]::OrdinalIgnoreCase) -and $forbiddenBookExtensions -ccontains [IO.Path]::GetExtension($path).ToLowerInvariant()) {
        Add-Error ('book配下のCSS・HTML・実行可能スクリプトはv1で公開できません: ' + $path)
    }
}
foreach ($collision in @($publicFiles | Group-Object { $_.ToLowerInvariant() } | Where-Object { $_.Count -gt 1 })) {
    Add-Error ('大文字小文字を無視すると衝突する公開パスがあります: ' + (($collision.Group | Sort-Object -CaseSensitive) -join ', '))
}
foreach ($path in $publicFiles) {
    $fullPath = Join-Path $root ($path.Replace('/', '\'))
    try {
        $item = Get-Item -LiteralPath $fullPath -Force
        $hasLinkType = @($item.PSObject.Properties.Name) -ccontains 'LinkType' -and -not [string]::IsNullOrWhiteSpace([string]$item.LinkType)
        $isReparsePoint = ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
        if ($hasLinkType -or $isReparsePoint) {
            Add-Error ('未追跡候補を含むsymlink/reparse pointは公開できません: ' + $path)
        }
    }
    catch {
        Add-Error ('公開対象パスを検査できません: ' + $path)
    }
}

$basePaths = @()
$baseByPath = @{}
$groupIds = @()
foreach ($group in @($rights.baseGroups)) {
    $baseFields = @('id', 'paths', 'materialTypes', 'rightsClass', 'sourceIds', 'provenanceJa', 'nextActionJa')
    if (-not (Test-ObjectShape -Object $group -Context 'baseGroups[]' -Required $baseFields -Allowed $baseFields)) {
        continue
    }
    $groupId = [string]$group.id
    [void](Require-Text -Value $groupId -Context 'baseGroups[].id')
    if ($groupIds -ccontains $groupId) {
        Add-Error ('baseGroupsのidが重複しています: ' + $groupId)
    }
    $groupIds += $groupId
    if ($group.rightsClass -cne 'original') {
        Add-Error ('baseGroupsの既定分類はoriginalでなければなりません: ' + $groupId)
    }
    if (@($group.paths).Count -eq 0 -or @($group.materialTypes).Count -eq 0) {
        Add-Error ('baseGroupsのpathsとmaterialTypesは空にできません: ' + $groupId)
    }
    [void](Require-Text -Value $group.provenanceJa -Context ($groupId + '.provenanceJa'))
    [void](Require-Text -Value $group.nextActionJa -Context ($groupId + '.nextActionJa'))
    foreach ($sourceId in @($group.sourceIds)) {
        if ($sourceIds -cnotcontains [string]$sourceId) {
            Add-Error ('baseGroupsが未知の出典IDを参照しています: {0} -> {1}' -f $groupId, $sourceId)
        }
    }
    foreach ($pathValue in @($group.paths)) {
        $path = [string]$pathValue
        if (-not (Test-RepoPath -Value $path -Context ($groupId + '.paths'))) {
            continue
        }
        if ($basePaths -ccontains $path) {
            Add-Error ('baseGroupsでパスが重複しています: ' + $path)
        }
        else {
            $basePaths += $path
            $baseByPath[$path] = $group
        }
    }
}
Compare-Sets -Expected $publicFiles -Actual $basePaths -MissingLabel '台帳に未登録の公開ファイル' -ExtraLabel '台帳にだけ存在するパス'

foreach ($collision in @($basePaths | Group-Object { $_.ToLowerInvariant() } | Where-Object { $_.Count -gt 1 })) {
    Add-Error ('大文字小文字を無視すると衝突するパスがあります: ' + (($collision.Group | Sort-Object) -join ', '))
}

Push-Location $root
try {
    $modeLines = @(& git -c core.quotepath=false ls-files -s)
    if ($LASTEXITCODE -ne 0) {
        Add-Error 'git ls-files -sの実行に失敗しました。'
    }
}
finally {
    Pop-Location
}
$indexOidByPath = @{}
foreach ($modeLine in $modeLines) {
    if ([string]$modeLine -notmatch '^([0-9]{6}) ([0-9a-f]+) ([0-3])\t(.+)$') {
        Add-Error ('Git index entryを解釈できません: ' + [string]$modeLine)
        continue
    }
    $mode = [string]$matches[1]
    $indexOid = [string]$matches[2]
    $stage = [string]$matches[3]
    $indexPath = [string]$matches[4]
    if ($stage -cne '0') {
        Add-Error ('未解決のGit index entryは公開できません: ' + $indexPath)
        continue
    }
    if ($indexOidByPath.ContainsKey($indexPath)) {
        Add-Error ('Git indexのstage 0パスが重複しています: ' + $indexPath)
        continue
    }
    $indexOidByPath[$indexPath] = $indexOid
    if ($mode -cin @('120000', '160000')) {
        Add-Error ('symlinkまたはgitlink/submoduleは公開できません: ' + $indexPath)
    }
}

Push-Location $root
try {
    $stagedPaths = @(& git -c core.quotepath=false diff --cached --name-only)
    if ($LASTEXITCODE -ne 0) {
        Add-Error 'staged差分の確認に失敗しました。'
        $stagedPaths = @()
    }
}
finally {
    Pop-Location
}
if ($stagedPaths.Count -gt 0) {
    $indexPaths = @($indexOidByPath.Keys | Sort-Object -CaseSensitive)
    Compare-Sets -Expected $publicFiles -Actual $indexPaths -MissingLabel 'staged検証時にGit indexへ未登録の公開ファイル' -ExtraLabel 'staged検証時に作業ツリーへ存在しないGit indexパス'
    foreach ($indexPath in $indexPaths) {
        $workingOid = Get-BlobOid -RelativePath $indexPath
        if ([string]::IsNullOrWhiteSpace($workingOid)) {
            Add-Error ('staged検証時に作業ツリー内容をhash化できません: ' + $indexPath)
        }
        elseif ([string]$indexOidByPath[$indexPath] -cne $workingOid) {
            Add-Error ('Git indexと監査対象の作業ツリー内容が一致しません: ' + $indexPath)
        }
    }
}

$embeddedIds = @()
$embeddedByPath = @{}
foreach ($use in @($rights.embeddedUses)) {
    $commonFields = @('id', 'filePath', 'locatorJa', 'materialTypes', 'rightsClass', 'sourceIds', 'currentPublicationAllowed', 'nextActionJa')
    $permissionFields = $commonFields + @('permissionBasis', 'noticeMarker', 'licenseId', 'licenseUrl', 'attributionJa', 'modificationsJa', 'scopeOfPermissionJa')
    $quotationFields = $commonFields + @('noticeMarker', 'attributionJa', 'sourceLocationJa', 'purposeJa', 'necessityJa')
    $allUseFields = @($permissionFields + $quotationFields | Sort-Object -CaseSensitive -Unique)
    if (-not (Test-ObjectShape -Object $use -Context 'embeddedUses[]' -Required $commonFields -Allowed $allUseFields)) {
        continue
    }
    $useClass = [string]$use.rightsClass
    if ($useClass -cnotin @('permission', 'quotation')) {
        Add-Error ('embeddedUsesのrightsClassはpermissionまたはquotationでなければなりません: ' + [string]$use.id)
        continue
    }
    $classFields = if ($useClass -ceq 'permission') { $permissionFields } else { $quotationFields }
    if (-not (Test-ObjectShape -Object $use -Context ('embeddedUses.' + [string]$use.id) -Required $classFields -Allowed $classFields)) {
        continue
    }
    $useId = [string]$use.id
    $filePath = [string]$use.filePath
    foreach ($name in @('id', 'filePath', 'locatorJa', 'nextActionJa')) {
        [void](Require-Text -Value $use.$name -Context ($useId + '.' + $name))
    }
    if (@($use.materialTypes).Count -eq 0 -or @($use.sourceIds).Count -eq 0) {
        Add-Error ('embeddedUsesのmaterialTypesとsourceIdsは空にできません: ' + $useId)
    }
    if ($embeddedIds -ccontains $useId) {
        Add-Error ('embeddedUsesのidが重複しています: ' + $useId)
    }
    $embeddedIds += $useId
    if ($basePaths -cnotcontains $filePath) {
        Add-Error ('embeddedUsesが未登録ファイルを参照しています: {0} -> {1}' -f $useId, $filePath)
    }
    if (-not $embeddedByPath.ContainsKey($filePath)) {
        $embeddedByPath[$filePath] = New-Object System.Collections.ArrayList
    }
    [void]$embeddedByPath[$filePath].Add($use)
    if ($use.currentPublicationAllowed -ne $true) {
        Add-Error ('公開素材のcurrentPublicationAllowedはtrueでなければなりません: ' + $useId)
    }
    foreach ($sourceId in @($use.sourceIds)) {
        if ($sourceIds -cnotcontains [string]$sourceId) {
            Add-Error ('embeddedUsesが未知の出典IDを参照しています: {0} -> {1}' -f $useId, $sourceId)
        }
    }
    if ($useClass -ceq 'permission') {
        foreach ($name in @('permissionBasis', 'noticeMarker', 'licenseId', 'attributionJa', 'modificationsJa', 'scopeOfPermissionJa')) {
            [void](Require-Text -Value $use.$name -Context ($useId + '.' + $name))
        }
        [void](Test-HttpsUri -Value $use.licenseUrl -Context ($useId + '.licenseUrl'))
    }
    else {
        foreach ($name in @('noticeMarker', 'sourceLocationJa', 'purposeJa', 'necessityJa', 'attributionJa')) {
            [void](Require-Text -Value $use.$name -Context ($useId + '.' + $name))
        }
    }
    if ($basePaths -ccontains $filePath) {
        $noticeText = Read-Utf8 -Path (Join-Path $root ($filePath.Replace('/', '\'))) -DisplayPath $filePath
        if ($null -eq $noticeText -or -not $noticeText.Contains([string]$use.noticeMarker)) {
            Add-Error ('第三者素材の帰属・引用表示markerが見つかりません: ' + $useId)
        }
    }
}

foreach ($review in @($rights.restrictedSourceReviews)) {
    $reviewFields = @('id', 'filePath', 'sourceIds', 'comparedLocationJa', 'rightsClass', 'copiedOrTranslatedExpressionFound', 'findingJa', 'reviewedAt')
    if (-not (Test-ObjectShape -Object $review -Context 'restrictedSourceReviews[]' -Required $reviewFields -Allowed $reviewFields)) {
        continue
    }
    foreach ($name in @('id', 'filePath', 'comparedLocationJa', 'findingJa', 'reviewedAt')) {
        [void](Require-Text -Value $review.$name -Context ('restrictedSourceReviews.' + [string]$review.id + '.' + $name))
    }
    if (@($review.sourceIds).Count -eq 0) {
        Add-Error ('restrictedSourceReviewsには出典IDが必要です: ' + [string]$review.id)
    }
    if ($basePaths -cnotcontains [string]$review.filePath) {
        Add-Error ('restrictedSourceReviewsが未登録ファイルを参照しています: ' + [string]$review.id)
    }
    if ($review.rightsClass -cne 'original' -or $review.copiedOrTranslatedExpressionFound -ne $false) {
        Add-Error ('制限資料の表現を複製・翻訳していないことを確認できません: ' + [string]$review.id)
    }
    foreach ($sourceId in @($review.sourceIds)) {
        if ($sourceIds -cnotcontains [string]$sourceId) {
            Add-Error ('restrictedSourceReviewsが未知の出典IDを参照しています: ' + [string]$sourceId)
        }
    }
}

$exceptions = $rights.contentVerificationExceptions
$exceptionPaths = @($exceptions.PSObject.Properties | ForEach-Object { $_.Name })
Compare-Sets -Expected @('metadata/rights.json', 'RIGHTS.md') -Actual $exceptionPaths -MissingLabel 'contentVerificationExceptionsに不足' -ExtraLabel 'contentVerificationExceptionsに未知のパス'
if ($exceptions.'metadata/rights.json' -cne 'self-registry' -or $exceptions.'RIGHTS.md' -cne 'generated-ledger') {
    Add-Error 'contentVerificationExceptionsの理由が不正です。'
}

$oidMap = $rights.fileBlobOids
$oidPaths = @($oidMap.PSObject.Properties | ForEach-Object { $_.Name })
$expectedOidPaths = @($publicFiles | Where-Object { $exceptionPaths -cnotcontains $_ })
Compare-Sets -Expected $expectedOidPaths -Actual $oidPaths -MissingLabel 'fileBlobOidsに不足するパス' -ExtraLabel 'fileBlobOidsにだけ存在するパス'
$objectFormat = 'sha1'
Push-Location $root
try {
    $formatOutput = [string](& git rev-parse --show-object-format 2>$null)
    if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($formatOutput)) {
        $objectFormat = $formatOutput.Trim()
    }
}
finally {
    Pop-Location
}
$oidPattern = if ($objectFormat -ceq 'sha256') { '^[0-9a-f]{64}$' } else { '^[0-9a-f]{40}$' }
if ($objectFormat -cnotin @('sha1', 'sha256')) {
    Add-Error ('未対応のGit object formatです: ' + $objectFormat)
}
foreach ($property in @($oidMap.PSObject.Properties)) {
    $path = [string]$property.Name
    $expectedOid = [string]$property.Value
    if ($expectedOid -notmatch $oidPattern) {
        Add-Error ('fileBlobOidsがGit object formatと一致しません: {0} ({1})' -f $path, $objectFormat)
        continue
    }
    if ($publicFiles -ccontains $path) {
        $actualOid = Get-BlobOid -RelativePath $path
        if ($null -eq $actualOid -or $actualOid -cne $expectedOid) {
            Add-Error ('内容変更後の権利再確認が未記録です: ' + $path)
        }
    }
}

$problemReview = $rights.problemSetReview
$problemReviewShapeOk = Test-ObjectShape -Object $problemReview -Context 'problemSetReview' -Required @('paths', 'rightsClass', 'provenanceJa', 'nextActionJa') -Allowed @('paths', 'rightsClass', 'provenanceJa', 'nextActionJa')
if (-not $problemReviewShapeOk) {
    $problemReview = [pscustomobject]@{ paths = @(); rightsClass = ''; provenanceJa = ''; nextActionJa = '' }
}
if ($problemReview.rightsClass -cne 'original') {
    Add-Error '既存問題セットはoriginalとして確認されなければなりません。'
}
[void](Require-Text -Value $problemReview.provenanceJa -Context 'problemSetReview.provenanceJa')
[void](Require-Text -Value $problemReview.nextActionJa -Context 'problemSetReview.nextActionJa')
$actualProblemPaths = @()
foreach ($path in @($publicFiles | Where-Object { $_ -like 'book/*.md' })) {
    $text = Read-Utf8 -Path (Join-Path $root ($path.Replace('/', '\'))) -DisplayPath $path
    if ($null -ne $text -and [regex]::IsMatch($text, '(?m)^## (練習|問題|演習)(?:\s|――|：|$)')) {
        $actualProblemPaths += $path
    }
}
$registeredProblemPaths = @($problemReview.paths | ForEach-Object { [string]$_ })
Compare-Sets -Expected $actualProblemPaths -Actual $registeredProblemPaths -MissingLabel 'problemSetReviewに未登録の問題ファイル' -ExtraLabel 'problemSetReviewにだけ存在する問題ファイル'

$blockquoteLines = @()
foreach ($path in @($publicFiles | Where-Object { $_ -like '*.md' })) {
    $text = Read-Utf8 -Path (Join-Path $root ($path.Replace('/', '\'))) -DisplayPath $path
    if ($null -eq $text) { continue }
    $lines = [regex]::Split($text, '\r?\n')
    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index] -match '^ {0,3}>\s*(\S.*)$') {
            $blockquoteLines += [pscustomobject]@{ Path = $path; Line = $index + 1; Text = [string]$lines[$index] }
        }
    }
    if ([regex]::IsMatch($text, '「[^」]{80,}」|『[^』]{80,}』|“[^”]{80,}”|"[^"\r\n]{120,}"')) {
        Add-Error ('80文字以上の引用符付き候補を個別確認してください: ' + $path)
    }
    if ([regex]::IsMatch($text, '(?i)<\s*(blockquote|q|cite)\b')) {
        Add-Error ('HTML引用候補を個別登録してください: ' + $path)
    }
}
$blockquoteReviews = @()
foreach ($review in @($rights.blockquoteReviews)) {
    $blockquoteFields = @('path', 'marker', 'rightsClass', 'provenanceJa', 'disposition')
    if (-not (Test-ObjectShape -Object $review -Context 'blockquoteReviews[]' -Required $blockquoteFields -Allowed $blockquoteFields)) {
        continue
    }
    foreach ($name in @('path', 'marker', 'provenanceJa', 'disposition')) {
        [void](Require-Text -Value $review.$name -Context ('blockquoteReviews.' + [string]$review.path + '.' + $name))
    }
    $blockquoteReviews += $review
}
foreach ($line in $blockquoteLines) {
    $matches = @($blockquoteReviews | Where-Object {
        [string]$_.path -ceq $line.Path -and $line.Text.Contains([string]$_.marker)
    })
    if ($matches.Count -ne 1) {
        Add-Error ('Markdown引用枠の処理記録が一意ではありません: {0}:{1}' -f $line.Path, $line.Line)
    }
}
foreach ($review in $blockquoteReviews) {
    $matches = @($blockquoteLines | Where-Object {
        $_.Path -ceq [string]$review.path -and $_.Text.Contains([string]$review.marker)
    })
    if ($matches.Count -ne 1) {
        Add-Error ('blockquoteReviewsのmarkerが一意に一致しません: {0} -> {1}' -f $review.path, $review.marker)
    }
    if ($review.rightsClass -notin @('original', 'quotation')) {
        Add-Error ('blockquoteReviewsのrightsClassが不正です: ' + [string]$review.path)
    }
    elseif ($review.rightsClass -eq 'quotation') {
        $quotationEvidence = @($rights.embeddedUses | Where-Object {
            $_.rightsClass -eq 'quotation' -and [string]$_.filePath -ceq [string]$review.path
        })
        if ($quotationEvidence.Count -eq 0) {
            Add-Error ('quotationのMarkdown引用枠にembeddedUsesの引用証拠がありません: ' + [string]$review.path)
        }
    }
}

$assetReview = $rights.assetReview
$assetReviewFields = @('binaryAssetExtensions', 'trackedAssets', 'embeddedDiagrams')
$assetReviewShapeOk = Test-ObjectShape -Object $assetReview -Context 'assetReview' -Required $assetReviewFields -Allowed $assetReviewFields
if (-not $assetReviewShapeOk) {
    $assetReview = [pscustomobject]@{ binaryAssetExtensions = @(); trackedAssets = @(); embeddedDiagrams = @() }
}
$assetExtensions = @($assetReview.binaryAssetExtensions | ForEach-Object { ([string]$_).ToLowerInvariant() })
$requiredAssetExtensions = @(
    '.png', '.jpg', '.jpeg', '.gif', '.svg', '.webp', '.avif', '.bmp', '.tif', '.tiff', '.ico',
    '.pdf', '.doc', '.docx', '.ppt', '.pptx', '.xls', '.xlsx', '.odt', '.ods', '.odp',
    '.zip', '.7z', '.tar', '.gz', '.mp3', '.wav', '.ogg', '.m4a', '.mp4', '.mov', '.webm', '.avi',
    '.woff', '.woff2', '.ttf', '.otf'
)
Compare-Sets -Expected $requiredAssetExtensions -Actual $assetExtensions -MissingLabel 'binaryAssetExtensionsに不足' -ExtraLabel 'binaryAssetExtensionsに未知の拡張子'
$actualAssets = @($publicFiles | Where-Object { $assetExtensions -ccontains [System.IO.Path]::GetExtension($_).ToLowerInvariant() })
$registeredAssets = @($assetReview.trackedAssets | ForEach-Object { [string]$_.path })
Compare-Sets -Expected $actualAssets -Actual $registeredAssets -MissingLabel 'assetReviewに未登録のバイナリ素材' -ExtraLabel 'assetReviewにだけ存在するバイナリ素材'
$assetEmbeddedUseIds = @()
foreach ($asset in @($assetReview.trackedAssets)) {
    $assetFields = @('path', 'rightsClass', 'currentPublicationAllowed', 'metadataChecked', 'provenanceJa', 'sourceIds', 'nextActionJa')
    $assetAllowed = $assetFields + @('embeddedUseId')
    if (-not (Test-ObjectShape -Object $asset -Context 'assetReview.trackedAssets[]' -Required $assetFields -Allowed $assetAllowed)) {
        continue
    }
    foreach ($name in @('path', 'provenanceJa', 'nextActionJa')) {
        [void](Require-Text -Value $asset.$name -Context ('trackedAssets.' + [string]$asset.path + '.' + $name))
    }
    if ($asset.rightsClass -notin @('original', 'permission', 'quotation') -or $asset.currentPublicationAllowed -ne $true -or $asset.metadataChecked -ne $true) {
        Add-Error ('公開バイナリ素材の権利・公開・メタデータ確認が不足しています: ' + [string]$asset.path)
    }
    $assetSourceIds = @($asset.sourceIds | ForEach-Object { [string]$_ })
    if ($asset.rightsClass -eq 'original') {
        if ($assetSourceIds.Count -ne 0 -or (Has-Property -Object $asset -Name 'embeddedUseId')) {
            Add-Error ('自作バイナリ素材に第三者出典またはembeddedUseIdを指定できません: ' + [string]$asset.path)
        }
    }
    else {
        if ($assetSourceIds.Count -eq 0) {
            Add-Error ('第三者バイナリ素材のsourceIdsは空にできません: ' + [string]$asset.path)
        }
        foreach ($sourceId in $assetSourceIds) {
            if ($sourceIds -cnotcontains $sourceId) {
                Add-Error ('第三者バイナリ素材が未知の出典IDを参照しています: {0} -> {1}' -f $asset.path, $sourceId)
            }
        }
        if (-not (Has-Property -Object $asset -Name 'embeddedUseId') -or $embeddedIds -cnotcontains [string]$asset.embeddedUseId) {
            Add-Error ('第三者バイナリ素材に有効なembeddedUseIdがありません: ' + [string]$asset.path)
        }
        else {
            $embeddedUseId = [string]$asset.embeddedUseId
            if ($assetEmbeddedUseIds -ccontains $embeddedUseId) {
                Add-Error ('複数のバイナリ素材が同じembeddedUseIdを共有しています: ' + $embeddedUseId)
            }
            $assetEmbeddedUseIds += $embeddedUseId
            $linkedUses = @($rights.embeddedUses | Where-Object { [string]$_.id -ceq $embeddedUseId })
            if ($linkedUses.Count -ne 1) {
                Add-Error ('第三者バイナリ素材のembeddedUseIdが一意ではありません: ' + [string]$asset.path)
            }
            else {
                $linkedUse = $linkedUses[0]
                if ([string]$linkedUse.filePath -cne [string]$asset.path -or [string]$linkedUse.rightsClass -cne [string]$asset.rightsClass) {
                    Add-Error ('第三者バイナリ素材とembeddedUseのパスまたは権利状態が一致しません: ' + [string]$asset.path)
                }
                Compare-Sets -Expected $assetSourceIds -Actual @($linkedUse.sourceIds | ForEach-Object { [string]$_ }) -MissingLabel ('第三者バイナリ素材のembeddedUseに不足する出典ID (' + [string]$asset.path + ')') -ExtraLabel ('第三者バイナリ素材のembeddedUseにだけ存在する出典ID (' + [string]$asset.path + ')')
            }
        }
    }
}

function Normalize-ReferenceLabel {
    param([AllowNull()]$Value)
    if ($null -eq $Value) { return '' }
    return ([regex]::Replace(([string]$Value).Trim(), '\s+', ' ')).ToLowerInvariant()
}

function Test-MarkdownImageTarget {
    param(
        [Parameter(Mandatory = $true)][string]$Target,
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$SourceFullPath,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]]$RegisteredAssets
    )
    $script:imageReferenceCount++
    $cleanTarget = $Target.Trim()
    if ($cleanTarget.StartsWith('<') -and $cleanTarget.EndsWith('>')) {
        $cleanTarget = $cleanTarget.Substring(1, $cleanTarget.Length - 2)
    }
    if ([string]::IsNullOrWhiteSpace($cleanTarget)) {
        Add-Error ('Markdown画像の参照先が空です: ' + $SourcePath)
        return
    }
    if ($cleanTarget -match '^(?i:https?:|data:|//|[a-z][a-z0-9+.-]*:)') {
        $script:remoteImageCount++
        return
    }
    $pathTarget = [regex]::Split($cleanTarget, '[?#]', 2)[0]
    try {
        $resolved = [System.IO.Path]::GetFullPath((Join-Path (Split-Path $SourceFullPath -Parent) $pathTarget))
        $rootPrefix = $root.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
        if (-not $resolved.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase)) {
            Add-Error ('Markdown画像がリポジトリ外を参照しています: {0} -> {1}' -f $SourcePath, $Target)
            return
        }
        $relative = $resolved.Substring($rootPrefix.Length).Replace('\', '/')
        if ($RegisteredAssets -cnotcontains $relative) {
            Add-Error ('Markdown画像がassetReviewへ登録されていません: {0} -> {1}' -f $SourcePath, $Target)
        }
    }
    catch {
        Add-Error ('Markdown画像の参照先を安全に解決できません: {0} -> {1}' -f $SourcePath, $Target)
    }
}

$imageReferenceCount = 0
$remoteImageCount = 0
$mermaidCount = 0
foreach ($path in @($publicFiles | Where-Object { $_ -like '*.md' })) {
    $fullPath = Join-Path $root ($path.Replace('/', '\'))
    $text = Read-Utf8 -Path $fullPath -DisplayPath $path
    if ($null -eq $text) { continue }
    if ([regex]::IsMatch($text, '(?i)(?<![a-z0-9+.-])data:')) {
        Add-Error ('Markdown内のdata URIまたはdataスキーム表記はv1で公開できません: ' + $path)
    }
    if ([regex]::IsMatch($text, '!\[[^\]\r\n]*\[')) {
        Add-Error ('入れ子角括弧を含むMarkdown画像記法はv1で公開できません: ' + $path)
    }
    $inlineImages = @([regex]::Matches($text, '!\[[^\]]*\]\(\s*(?:<([^>]+)>|([^\s\)]+))(?:\s+["''][^\)]*)?\)'))
    foreach ($match in $inlineImages) {
        $target = if ($match.Groups[1].Success) { [string]$match.Groups[1].Value } else { [string]$match.Groups[2].Value }
        Test-MarkdownImageTarget -Target $target -SourcePath $path -SourceFullPath $fullPath -RegisteredAssets $registeredAssets
    }
    $referenceTargets = @{}
    foreach ($definition in @([regex]::Matches($text, '(?m)^ {0,3}\[([^\]]+)\]:\s*(?:<([^>]+)>|(\S+))'))) {
        $label = Normalize-ReferenceLabel $definition.Groups[1].Value
        $target = if ($definition.Groups[2].Success) { [string]$definition.Groups[2].Value } else { [string]$definition.Groups[3].Value }
        if (-not $referenceTargets.ContainsKey($label)) {
            $referenceTargets[$label] = $target
        }
    }
    foreach ($match in @([regex]::Matches($text, '!\[([^\]]*)\]\[([^\]]*)\]'))) {
        $label = ([string]$match.Groups[2].Value).Trim()
        if ($label -eq '') { $label = ([string]$match.Groups[1].Value).Trim() }
        $key = Normalize-ReferenceLabel $label
        if (-not $referenceTargets.ContainsKey($key)) {
            Add-Error ('Markdown参照形式画像の定義がありません: {0} -> {1}' -f $path, $label)
            continue
        }
        Test-MarkdownImageTarget -Target ([string]$referenceTargets[$key]) -SourcePath $path -SourceFullPath $fullPath -RegisteredAssets $registeredAssets
    }
    foreach ($match in @([regex]::Matches($text, '!\[([^\]\r\n]+)\](?![\(\[])'))) {
        $label = [string]$match.Groups[1].Value
        $key = Normalize-ReferenceLabel $label
        if ($referenceTargets.ContainsKey($key)) {
            Test-MarkdownImageTarget -Target ([string]$referenceTargets[$key]) -SourcePath $path -SourceFullPath $fullPath -RegisteredAssets $registeredAssets
        }
        else {
            Add-Error ('解決できないMarkdown短縮参照画像または未対応画像記法があります: {0} -> {1}' -f $path, $label)
        }
    }
    $rawHtmlText = $text
    $rawHtmlTagPattern = '(?is)</[a-z][a-z0-9-]*\s*>|<[a-z][a-z0-9-]*(?:\s+[a-z_:][a-z0-9_.:-]*(?:\s*=\s*(?:"[^"]*"|''[^'']*''|[^ ''"=<>`]+))?)*\s*/?>'
    foreach ($rawTag in @([regex]::Matches($rawHtmlText, $rawHtmlTagPattern))) {
        $tagText = [string]$rawTag.Value
        $safeRawTag =
            $tagText -match '^(?i:<br\s*/?>)$' -or
            $tagText -match '^(?i:</a\s*>)$' -or
            $tagText -match '^(?i:<a\s+id="[a-z0-9][a-z0-9_.:-]*"\s*>)$' -or
            $tagText -match '^(?i:<(?:backlog-id|doi)>)$'
        if (-not $safeRawTag) {
            Add-Error ('未許可のraw HTMLタグはv1で公開できません: {0} -> {1}' -f $path, $tagText)
        }
    }
    $htmlMedia = @([regex]::Matches($text, '(?i)<\s*(img|picture|source|video|audio|svg|image|use|object|embed|iframe)\b[^>]*>'))
    $imageReferenceCount += $htmlMedia.Count
    if ($htmlMedia.Count -gt 0) {
        Add-Error ('HTML埋込メディアはv1で公開できません: ' + $path)
    }
    $cssMedia = @([regex]::Matches($text, '(?is)<[^>]*\bstyle\s*=[^>]*\burl\s*\(|<style\b[^>]*>.*?\burl\s*\('))
    $imageReferenceCount += $cssMedia.Count
    if ($cssMedia.Count -gt 0) {
        Add-Error ('HTML/CSS埋込メディアはv1で公開できません: ' + $path)
    }
    $mermaidBodies = New-Object System.Collections.ArrayList
    $activeFenceChar = ''
    $activeFenceLength = 0
    $activeFenceIsMermaid = $false
    $currentMermaidLines = $null
    foreach ($markdownLine in @($text -split '\r?\n')) {
        if ($activeFenceChar -eq '') {
            if ($markdownLine -notmatch '^ {0,3}([`~]{3,})([^\r\n]*)$') { continue }
            $fenceRun = [string]$matches[1]
            $fenceChar = [string]$fenceRun[0]
            if (($fenceRun -replace [regex]::Escape($fenceChar), '') -ne '') { continue }
            $fenceInfo = [string]$matches[2]
            if ($fenceChar -ceq [string][char]96 -and $fenceInfo.Contains([string][char]96)) { continue }
            $activeFenceChar = $fenceChar
            $activeFenceLength = $fenceRun.Length
            $trimmedInfo = $fenceInfo.Trim()
            $activeFenceIsMermaid = [regex]::IsMatch($trimmedInfo, '^(?i:mermaid)(?:\s|$)')
            if ($activeFenceIsMermaid) {
                if (-not [string]::Equals($trimmedInfo, 'mermaid', [StringComparison]::OrdinalIgnoreCase)) {
                    Add-Error ('Mermaidのinfo stringはv1ではmermaidだけに限定します: ' + $path)
                }
                $currentMermaidLines = New-Object System.Collections.ArrayList
            }
            continue
        }
        $isClosingFence = $false
        if ($markdownLine -match '^ {0,3}([`~]{3,})[ \t]*$') {
            $closingRun = [string]$matches[1]
            if (($closingRun -replace [regex]::Escape([string]$activeFenceChar), '') -eq '' -and
                [string]$closingRun[0] -ceq [string]$activeFenceChar -and
                $closingRun.Length -ge $activeFenceLength) {
                $isClosingFence = $true
            }
        }
        if ($isClosingFence) {
            if ($activeFenceIsMermaid) {
                [void]$mermaidBodies.Add((@($currentMermaidLines) -join $lf))
            }
            $activeFenceChar = ''
            $activeFenceLength = 0
            $activeFenceIsMermaid = $false
            $currentMermaidLines = $null
            continue
        }
        if ($activeFenceIsMermaid) {
            [void]$currentMermaidLines.Add([string]$markdownLine)
        }
    }
    if ($activeFenceIsMermaid) {
        Add-Error ('Mermaidブロックに対応する閉じfenceがありません: ' + $path)
    }
    $mermaidCandidateCount = [regex]::Matches($text, '(?im)(?:`{3,}|~{3,})[ \t]*mermaid(?:[ \t]*$|[ \t]+[^\r\n]*$)').Count
    if ($mermaidCandidateCount -ne $mermaidBodies.Count) {
        Add-Error ('Mermaidブロックを安全に解釈できません: ' + $path)
    }
    foreach ($mermaidBodyValue in @($mermaidBodies)) {
        $mermaidBody = [string]$mermaidBodyValue
        if ([regex]::IsMatch($mermaidBody, '(?i)(?:https?:|data:|//|url\s*\(|\b(?:click|href|image|icon|img)\b)')) {
            Add-Error ('Mermaid内の外部参照・画像・クリック動作はv1で公開できません: ' + $path)
        }
    }
    $mermaidCount += $mermaidBodies.Count
}
if ($remoteImageCount -gt 0) {
    Add-Error ('remoteまたはdata URI画像は公開できません: count=' + $remoteImageCount)
}
$registeredDiagrams = @($assetReview.embeddedDiagrams)
if ($mermaidCount -ne $registeredDiagrams.Count) {
    Add-Error ('Mermaid図の実数と記録数が一致しません: actual={0}, registered={1}' -f $mermaidCount, $registeredDiagrams.Count)
}
foreach ($diagram in $registeredDiagrams) {
    $diagramFields = @('path', 'kind', 'marker', 'rightsClass', 'provenanceJa')
    if (-not (Test-ObjectShape -Object $diagram -Context 'assetReview.embeddedDiagrams[]' -Required $diagramFields -Allowed $diagramFields)) {
        continue
    }
    foreach ($name in @('path', 'kind', 'marker', 'provenanceJa')) {
        [void](Require-Text -Value $diagram.$name -Context ('embeddedDiagrams.' + [string]$diagram.path + '.' + $name))
    }
    $path = [string]$diagram.path
    if ($diagram.rightsClass -cne 'original' -or $basePaths -cnotcontains $path) {
        Add-Error ('埋込図の権利状態またはパスが不正です: ' + $path)
        continue
    }
    $text = Read-Utf8 -Path (Join-Path $root ($path.Replace('/', '\'))) -DisplayPath $path
    if ($null -eq $text -or @([regex]::Matches($text, [regex]::Escape([string]$diagram.marker))).Count -ne 1) {
        Add-Error ('embeddedDiagramsのmarkerが見つかりません: ' + $path)
    }
}

$externalLinkPairs = @()
$exactLinkScanExceptions = @('metadata/rights.json', 'RIGHTS.md')
foreach ($path in $publicFiles) {
    $fullPath = Join-Path $root ($path.Replace('/', '\'))
    $stream = $null
    $buffer = New-Object byte[] 4096
    $prefixCount = 0
    try {
        $stream = [IO.File]::OpenRead($fullPath)
        $prefixCount = $stream.Read($buffer, 0, $buffer.Length)
    }
    catch {
        Add-Error ('ファイル先頭を読めません: ' + $path)
        continue
    }
    finally {
        if ($null -ne $stream) { $stream.Dispose() }
    }
    $asciiPrefix = [Text.Encoding]::ASCII.GetString($buffer, 0, $prefixCount)
    $lfsPrefix = 'version ' + 'https' + '://git-lfs.github.com/spec/v1'
    if ($asciiPrefix.StartsWith($lfsPrefix, [StringComparison]::Ordinal)) {
        Add-Error ('Git LFS pointerは公開できません: ' + $path)
    }
    $knownBinarySignature = $false
    if ($prefixCount -ge 4) {
        $knownBinarySignature =
            ($buffer[0] -eq 0x89 -and $buffer[1] -eq 0x50 -and $buffer[2] -eq 0x4E -and $buffer[3] -eq 0x47) -or
            ($buffer[0] -eq 0xFF -and $buffer[1] -eq 0xD8 -and $buffer[2] -eq 0xFF) -or
            $asciiPrefix.StartsWith('GIF87a') -or $asciiPrefix.StartsWith('GIF89a') -or
            $asciiPrefix.StartsWith('%PDF-') -or $asciiPrefix.StartsWith('PK' + [char]3 + [char]4) -or
            ($prefixCount -ge 6 -and $buffer[0] -eq 0x37 -and $buffer[1] -eq 0x7A -and $buffer[2] -eq 0xBC -and $buffer[3] -eq 0xAF -and $buffer[4] -eq 0x27 -and $buffer[5] -eq 0x1C) -or
            $asciiPrefix.StartsWith('RIFF') -or $asciiPrefix.StartsWith('wOFF') -or $asciiPrefix.StartsWith('wOF2') -or
            $asciiPrefix.StartsWith('OTTO') -or $asciiPrefix.StartsWith('ID3') -or
            ($buffer[0] -eq 0x1F -and $buffer[1] -eq 0x8B) -or
            ($buffer[0] -eq 0x42 -and $buffer[1] -eq 0x4D) -or
            ($buffer[0] -eq 0xD0 -and $buffer[1] -eq 0xCF -and $buffer[2] -eq 0x11 -and $buffer[3] -eq 0xE0) -or
            ($buffer[0] -eq 0x00 -and $buffer[1] -eq 0x01 -and $buffer[2] -eq 0x00 -and $buffer[3] -eq 0x00) -or
            ($buffer[0] -eq 0x49 -and $buffer[1] -eq 0x49 -and $buffer[2] -eq 0x2A -and $buffer[3] -eq 0x00) -or
            ($buffer[0] -eq 0x4D -and $buffer[1] -eq 0x4D -and $buffer[2] -eq 0x00 -and $buffer[3] -eq 0x2A) -or
            ($buffer[0] -eq 0x00 -and $buffer[1] -eq 0x00 -and $buffer[2] -eq 0x01 -and $buffer[3] -eq 0x00) -or
            ($prefixCount -ge 8 -and $asciiPrefix.Substring(4, 4) -ceq 'ftyp')
    }
    $containsNul = $false
    for ($byteIndex = 0; $byteIndex -lt $prefixCount; $byteIndex++) {
        if ($buffer[$byteIndex] -eq 0) { $containsNul = $true; break }
    }
    if ($actualAssets -cnotcontains $path -and ($knownBinarySignature -or $containsNul)) {
        Add-Error ('バイナリ素材が未登録の拡張子で隠されています: ' + $path)
    }
    if ([IO.Path]::GetExtension($path).ToLowerInvariant() -eq '.svg') {
        $svgText = Read-Utf8 -Path $fullPath -DisplayPath $path
        if ($null -ne $svgText -and [regex]::IsMatch($svgText, '(?i)(?:href|xlink:href|src)\s*=\s*["'']\s*(?:https?:|data:|//)|url\(\s*(?:https?:|data:|//)')) {
            Add-Error ('SVGのremote/data URI参照は公開できません: ' + $path)
        }
        continue
    }
    if ($actualAssets -ccontains $path) { continue }
    $text = Read-Utf8 -Path $fullPath -DisplayPath $path
    if ($null -eq $text -or $exactLinkScanExceptions -ccontains $path) { continue }
    foreach ($match in @([regex]::Matches($text, '(?i)https?://[^\s<>"''\]\)]+'))) {
        $url = ([string]$match.Value).TrimEnd([char[]]@('.', ',', ';', ':', '\'))
        $externalLinkPairs += ($path + [char]0 + $url)
    }
}
$externalLinkPairs = @($externalLinkPairs | Sort-Object -CaseSensitive -Unique)
$registeredExternalPairs = @()
foreach ($review in @($rights.externalLinkReviews)) {
    $linkFields = @('path', 'url', 'purposeJa', 'sourceIds')
    if (-not (Test-ObjectShape -Object $review -Context 'externalLinkReviews[]' -Required $linkFields -Allowed $linkFields)) {
        continue
    }
    foreach ($name in @('path', 'url', 'purposeJa')) {
        [void](Require-Text -Value $review.$name -Context ('externalLinkReviews.' + [string]$review.path + '.' + $name))
    }
    if ([string]$review.url -notmatch '^https://\S+$') {
        Add-Error ('externalLinkReviews.urlはhttps参照でなければなりません: ' + [string]$review.url)
    }
    if ($basePaths -cnotcontains [string]$review.path -or $exactLinkScanExceptions -ccontains [string]$review.path) {
        Add-Error ('externalLinkReviewsが検査対象外のパスを参照しています: ' + [string]$review.path)
    }
    foreach ($sourceId in @($review.sourceIds)) {
        if ($sourceIds -cnotcontains [string]$sourceId) {
            Add-Error ('externalLinkReviewsが未知の出典IDを参照しています: ' + [string]$sourceId)
        }
    }
    $registeredExternalPairs += ([string]$review.path + [char]0 + [string]$review.url)
}
foreach ($duplicate in @($registeredExternalPairs | Group-Object | Where-Object { $_.Count -gt 1 })) {
    Add-Error ('externalLinkReviewsのパスとURLが重複しています: ' + $duplicate.Name.Replace([char]0, ' -> '))
}
Compare-Sets -Expected $externalLinkPairs -Actual $registeredExternalPairs -MissingLabel 'externalLinkReviewsに未登録のURL参照' -ExtraLabel 'externalLinkReviewsにだけ存在するURL参照'

$unresolved = @($rights.unresolvedCandidates)
foreach ($candidate in $unresolved) {
    $candidateFields = @('id', 'candidateUri', 'reasonJa', 'nextActionJa', 'trackingUrl', 'rightsClass', 'currentPublicationAllowed')
    if (-not (Test-ObjectShape -Object $candidate -Context 'unresolvedCandidates[]' -Required $candidateFields -Allowed $candidateFields)) {
        continue
    }
    foreach ($name in @('id', 'reasonJa', 'nextActionJa')) {
        [void](Require-Text -Value $candidate.$name -Context ('unresolvedCandidates.' + [string]$candidate.id + '.' + $name))
    }
    [void](Test-HttpsUri -Value $candidate.candidateUri -Context ('unresolvedCandidates.' + [string]$candidate.id + '.candidateUri'))
    [void](Test-HttpsUri -Value $candidate.trackingUrl -Context ('unresolvedCandidates.' + [string]$candidate.id + '.trackingUrl'))
    if ($candidate.rightsClass -cne 'needs-review' -or $candidate.currentPublicationAllowed -ne $false) {
        Add-Error ('unresolvedCandidatesはneeds-review・公開不可でなければなりません: ' + [string]$candidate.id)
    }
    if ((Has-Property -Object $candidate -Name 'repositoryPath') -and $null -ne $candidate.repositoryPath) {
        Add-Error ('要確認候補はリポジトリ内パスを持てません: ' + [string]$candidate.id)
    }
}

$gitignoreText = Read-Utf8 -Path $gitignorePath -DisplayPath '.gitignore'
if ($null -ne $gitignoreText -and -not [regex]::IsMatch($gitignoreText, '(?m)^/quarantine/\s*$')) {
    Add-Error '.gitignoreに/quarantine/がありません。'
}
foreach ($path in $publicFiles) {
    if ($path.StartsWith('quarantine/', [StringComparison]::OrdinalIgnoreCase)) {
        Add-Error ('quarantine配下を追跡できません: ' + $path)
    }
}

$backlogText = Read-Utf8 -Path $backlogPath -DisplayPath 'BACKLOG.md'
if ($null -ne $backlogText) {
    if (-not [regex]::IsMatch($backlogText, '(?m)^- \[x\] \[P0\]\[R005\]\[LEGAL-001\]')) {
        Add-Error 'LEGAL-001は完了済みとして追跡されなければなりません。'
    }
    if (-not [regex]::IsMatch($backlogText, '(?m)^- \[x\] \[P0\]\[R005\]\[LEGAL-001\][^\r\n]*\r?\n  - 状態: done\r?$')) {
        Add-Error 'LEGAL-001はdoneでなければなりません。'
    }
}

$licenseText = Read-Utf8 -Path $licensePath -DisplayPath 'LICENSE.md'
if ($null -ne $licenseText) {
    $normalizedLicense = $licenseText -replace '\r\n?', $lf
    $thirdPartyMarker = $lf + '## Third-party materials'
    $thirdPartyIndex = $normalizedLicense.IndexOf($thirdPartyMarker, [StringComparison]::Ordinal)
    if ($thirdPartyIndex -lt 0) {
        Add-Error 'LICENSE.mdに第三者素材の分離区画がありません。'
    }
    else {
        $actualMitBlock = $normalizedLicense.Substring(0, $thirdPartyIndex)
        $expectedMitBlock = @'
MIT License

Copyright 2026 mathematics contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
'@
        if ($actualMitBlock -cne ($expectedMitBlock + $lf)) {
            Add-Error 'LICENSE.mdのMIT標準本文が、年・権利者欄を補った固定期待値と一致しません。'
        }
    }
    $requiredThirdPartyFragments = @(
        '## Third-party materials',
        'Open Source Initiative, The MIT License'
    )
    foreach ($fragment in $requiredThirdPartyFragments) {
        if (-not $licenseText.Contains($fragment)) {
            Add-Error ('LICENSE.mdに第三者素材の分離または照合先の表示が不足しています: ' + $fragment)
        }
    }
}

$readmeText = Read-Utf8 -Path $readmePath -DisplayPath 'README.md'
if ($null -ne $readmeText) {
    foreach ($fragment in @('[MIT License](LICENSE.md)', '第三者素材', '[RIGHTS.md](RIGHTS.md)')) {
        if (-not $readmeText.Contains($fragment)) {
            Add-Error ('README.mdにライセンス範囲または第三者素材の案内が不足しています: ' + $fragment)
        }
    }
}

$contributingText = Read-Utf8 -Path $contributingPath -DisplayPath 'CONTRIBUTING.md'
if ($null -ne $contributingText) {
    foreach ($fragment in @('## 貢献時のライセンス同意', '貢献を提出する権利を持つことを表明', '当該貢献を本リポジトリの [MIT License](LICENSE.md) の下で提供することに同意', '第三者素材を含める必要がある場合')) {
        if (-not $contributingText.Contains($fragment)) {
            Add-Error ('CONTRIBUTING.mdに貢献時の権利表明、MIT同意、または第三者素材の分離方針が不足しています: ' + $fragment)
        }
    }
}

$pullRequestTemplateText = Read-Utf8 -Path $pullRequestTemplatePath -DisplayPath '.github/pull_request_template.md'
if ($null -ne $pullRequestTemplateText -and -not $pullRequestTemplateText.Contains('独自の貢献はMIT Licenseで提供でき、第三者素材があれば個別条件と適用範囲を登録した。')) {
    Add-Error '.github/pull_request_template.mdにMIT提供可否と第三者素材登録の確認項目がありません。'
}

$linesOut = New-Object System.Collections.Generic.List[string]
[void]$linesOut.Add('<!-- BEGIN GENERATED RIGHTS -->')
[void]$linesOut.Add(('最終監査日: {0}' -f $rights.lastChecked))
[void]$linesOut.Add('')
[void]$linesOut.Add('## 判定')
[void]$linesOut.Add('')
[void]$linesOut.Add('全追跡ファイルは公開可能な権利状態として登録されています。要確認素材の本体は0件です。')
[void]$linesOut.Add('')
[void]$linesOut.Add('リポジトリの独自部分にはMIT Licenseが適用され、LEGAL-001に所有者の決定を記録しています。第三者素材区画には、MIT Licenseとは別に各ライセンス条件が適用されます。')
[void]$linesOut.Add('')
[void]$linesOut.Add('## 集計')
[void]$linesOut.Add('')
[void]$linesOut.Add('| 項目 | 件数 |')
[void]$linesOut.Add('|---|---:|')
[void]$linesOut.Add(('| 監査対象ファイル | {0} |' -f $publicFiles.Count))
[void]$linesOut.Add(('| 自作を既定とするファイル | {0} |' -f $basePaths.Count))
[void]$linesOut.Add(('| 利用許諾済みの埋込区画 | {0} |' -f @($rights.embeddedUses | Where-Object { $_.rightsClass -eq 'permission' }).Count))
[void]$linesOut.Add(('| 適法な引用区画 | {0} |' -f @($rights.embeddedUses | Where-Object { $_.rightsClass -eq 'quotation' }).Count))
[void]$linesOut.Add(('| 要確認候補 | {0} |' -f $unresolved.Count))
[void]$linesOut.Add(('| 問題・練習を含むファイル | {0} |' -f $registeredProblemPaths.Count))
[void]$linesOut.Add(('| Markdown引用枠の確認 | {0} |' -f $blockquoteReviews.Count))
[void]$linesOut.Add(('| 追跡バイナリ素材 | {0} |' -f $registeredAssets.Count))
[void]$linesOut.Add(('| 自作Mermaid図 | {0} |' -f $registeredDiagrams.Count))
[void]$linesOut.Add(('| Markdown画像参照 | {0} |' -f $imageReferenceCount))
[void]$linesOut.Add(('| 外部URL参照の個別確認 | {0} |' -f $registeredExternalPairs.Count))
[void]$linesOut.Add('')
[void]$linesOut.Add('## 来歴と制限資料の確認')
[void]$linesOut.Add('')
[void]$linesOut.Add(('- 導入コミット: {0}' -f (@($provenance.introductionCommits) -join '、')))
[void]$linesOut.Add(('- 来歴確認: {0}' -f (Table-Text $provenance.findingJa)))
[void]$linesOut.Add(('- 限界: {0}' -f (Table-Text $provenance.limitationJa)))
foreach ($review in @($rights.restrictedSourceReviews | Sort-Object id)) {
    [void]$linesOut.Add(('- {0}: {1} / 判定: 第三者表現の複製・翻訳なし。' -f (Table-Text $review.id), (Table-Text $review.findingJa)))
}
[void]$linesOut.Add('')
[void]$linesOut.Add('## 四つの権利分類')
[void]$linesOut.Add('')
[void]$linesOut.Add('| ID | 日本語 | 判定基準 |')
[void]$linesOut.Add('|---|---|---|')
foreach ($entry in @($rights.rightsClasses)) {
    [void]$linesOut.Add(('| {0} | {1} | {2} |' -f (Table-Text $entry.id), (Table-Text $entry.labelJa), (Table-Text $entry.definitionJa)))
}
[void]$linesOut.Add('')
[void]$linesOut.Add('## 全ファイル監査')
[void]$linesOut.Add('')
[void]$linesOut.Add('| パス | 素材種別 | 既定分類 | 出典ID | 埋込区画 | 内容確認 |')
[void]$linesOut.Add('|---|---|---|---|---|---|')
foreach ($path in @($publicFiles | Sort-Object)) {
    if (-not $baseByPath.ContainsKey($path)) {
        continue
    }
    $group = $baseByPath[$path]
    $uses = @()
    if ($embeddedByPath.ContainsKey($path)) {
        $uses = @($embeddedByPath[$path] | ForEach-Object { [string]$_.id })
    }
    $contentCheck = if ($exceptionPaths -ccontains $path) { [string]$exceptions.$path } else { 'Git blob OID確認済み' }
    [void]$linesOut.Add(('| [{0}]({0}) | {1} | {2} | {3} | {4} | {5} |' -f
        (Table-Text $path),
        (Table-Text (@($group.materialTypes) -join '、')),
        (Table-Text $classLabels[[string]$group.rightsClass]),
        (Table-Text (@($group.sourceIds) -join '<br>')),
        (Table-Text ($uses -join '<br>')),
        (Table-Text $contentCheck)))
}
[void]$linesOut.Add('')
[void]$linesOut.Add('## 第三者素材の許諾・引用区画')
[void]$linesOut.Add('')
[void]$linesOut.Add('| 利用ID | ファイル | 範囲 | 権利状態 | 出典ID | 根拠 | 改変・引用目的 | 必要な対応 |')
[void]$linesOut.Add('|---|---|---|---|---|---|---|---|')
foreach ($use in @($rights.embeddedUses | Sort-Object id)) {
    if ($use.rightsClass -ceq 'permission') {
        $basis = '[{0}]({1})' -f (Table-Text $use.licenseId), (Table-Text $use.licenseUrl)
        $detail = [string]$use.modificationsJa
    }
    else {
        $basis = '適法な引用：' + (Table-Text $use.sourceLocationJa)
        $detail = ('{0} / 必要性: {1}' -f (Table-Text $use.purposeJa), (Table-Text $use.necessityJa))
    }
    [void]$linesOut.Add(('| {0} | [{1}]({1}) | {2} | {3} | {4} | {5} | {6} | {7} |' -f
        (Table-Text $use.id),
        (Table-Text $use.filePath),
        (Table-Text $use.locatorJa),
        (Table-Text $classLabels[[string]$use.rightsClass]),
        (Table-Text (@($use.sourceIds) -join '<br>')),
        $basis,
        (Table-Text $detail),
        (Table-Text $use.nextActionJa)))
}
[void]$linesOut.Add('')
[void]$linesOut.Add('帰属表示と適用範囲:')
[void]$linesOut.Add('')
foreach ($use in @($rights.embeddedUses | Sort-Object id)) {
    if ($use.rightsClass -ceq 'permission') {
        $scope = [string]$use.scopeOfPermissionJa
    }
    else {
        $scope = ('出典位置: {0} / 目的: {1} / 必要性: {2}' -f $use.sourceLocationJa, $use.purposeJa, $use.necessityJa)
    }
    [void]$linesOut.Add(('- {0}: {1}。{2}' -f (Table-Text $use.id), (Table-Text $use.attributionJa), (Table-Text $scope)))
}
[void]$linesOut.Add('')
[void]$linesOut.Add('## 問題・引用枠・図版の監査')
[void]$linesOut.Add('')
[void]$linesOut.Add(('- 問題・練習: {0}ファイル。すべて自作として確認。' -f $registeredProblemPaths.Count))
$originalBlockquoteCount = @($blockquoteReviews | Where-Object { $_.rightsClass -ceq 'original' }).Count
$quotationBlockquoteCount = @($blockquoteReviews | Where-Object { $_.rightsClass -ceq 'quotation' }).Count
[void]$linesOut.Add(('- Markdown引用枠: {0}件（自作{1}件、適法な引用{2}件）。' -f $blockquoteReviews.Count, $originalBlockquoteCount, $quotationBlockquoteCount))
[void]$linesOut.Add(('- 追跡画像・PDF・文書・音声・動画: {0}件。Markdown画像参照: {1}件。' -f $registeredAssets.Count, $imageReferenceCount))
[void]$linesOut.Add(('- Mermaid図: {0}件。本書の依存関係から作成した自作図。' -f $registeredDiagrams.Count))
[void]$linesOut.Add('')
[void]$linesOut.Add('## 要確認素材の分離')
[void]$linesOut.Add('')
if ($unresolved.Count -eq 0) {
    [void]$linesOut.Add('要確認候補は0件です。将来の要確認素材は本体をGitへ追加せず、ローカルの quarantine/ へ隔離し、URL・理由・追跡先だけを記録します。')
}
else {
    foreach ($candidate in $unresolved | Sort-Object id) {
        [void]$linesOut.Add(('- {0}: {1} / 次作業: {2}' -f (Table-Text $candidate.id), (Table-Text $candidate.reasonJa), (Table-Text $candidate.nextActionJa)))
    }
}
[void]$linesOut.Add('')
[void]$linesOut.Add('## 更新規則')
[void]$linesOut.Add('')
[void]$linesOut.Add('1. 新規ファイル、図、問題、引用、第三者素材を追加する前にmetadata/rights.jsonへ登録する。')
[void]$linesOut.Add('2. 通常ファイルの内容を変えたら、権利差分を再確認してGit blob OIDを更新する。検証がOIDの自動承認更新を行うことはない。')
[void]$linesOut.Add('3. permissionには出典、ライセンス、帰属、改変、許諾範囲を記録し、quotationには引用範囲、目的、必要性、出典位置を記録する。')
[void]$linesOut.Add('4. needs-reviewの素材本体は追跡しない。外部リンクは出典表示であり、複製許諾を意味しない。')
[void]$linesOut.Add('5. 独自部分はMIT Licenseで提供し、第三者素材の個別条件と適用範囲を分離して維持する。')
[void]$linesOut.Add('<!-- END GENERATED RIGHTS -->')
$generatedBlock = $linesOut -join $lf

$preambleLines = @(
    '# 出典・権利状態監査台帳',
    '',
    'この台帳は、リポジトリ内の本文、図、表、問題、解答、コード、生成物を素材単位で監査し、公開可能性を確認するためのものです。数学的主張の根拠を記録する [SOURCES.md](SOURCES.md) と、リポジトリの独自部分に適用するMIT Licenseを収録する [LICENSE.md](LICENSE.md) とは役割を分けます。',
    '',
    '現在の第三者素材区画、出典、適用条件、帰属、改変内容は、下の「第三者素材の許諾・引用区画」に正本から列挙します。',
    '',
    '機械可読な正本は [metadata/rights.json](metadata/rights.json) です。このファイル全体は正本から決定的に作り、[scripts/validate_rights.ps1](scripts/validate_rights.ps1) で、全公開ファイルの登録、内容OID、第三者利用条件、問題・引用候補・画像・外部URL、要確認素材の公開分離を検証します。',
    '',
    '要確認素材の本体はGitへ追加しません。調査中にローカル保存が必要な場合は、追跡対象外の quarantine/ に隔離し、台帳またはIssueにはURL、理由、必要な次作業だけを残します。',
    ''
)
$expectedLedger = ($preambleLines -join $lf) + $lf + $generatedBlock + $lf
$ledgerText = Read-Utf8 -Path $ledgerPath -DisplayPath 'RIGHTS.md'
if ($null -ne $ledgerText) {
    $normalizedLedger = $ledgerText.Replace($crlf, $lf)
    if (-not $WriteLedger -and $normalizedLedger -cne $expectedLedger) {
        Add-Error 'RIGHTS.md全体が正本からの決定的生成結果と一致しません。-WriteLedgerで再生成してください。'
    }
}

if ($errors.Count -gt 0) {
    foreach ($message in $errors) {
        Write-Host ('[ERROR] ' + $message)
    }
    Write-Host ('権利台帳検証に失敗しました: error={0}' -f $errors.Count)
    exit 1
}

if ($PrintGeneratedBlock) {
    Write-Output $generatedBlock
    exit 0
}

if ($WriteLedger) {
    [System.IO.File]::WriteAllText($ledgerPath, $expectedLedger, $utf8NoBom)
    Write-Host ('RIGHTS.mdを更新しました: files={0}, uses={1}, unresolved={2}' -f $publicFiles.Count, @($rights.embeddedUses).Count, $unresolved.Count)
}
else {
    Write-Host ('権利台帳検証に成功しました: files={0}, uses={1}, problems={2}, blockquotes={3}, assets={4}, unresolved={5}' -f
        $publicFiles.Count,
        @($rights.embeddedUses).Count,
        $registeredProblemPaths.Count,
        $blockquoteReviews.Count,
        $registeredAssets.Count,
        $unresolved.Count)
}

exit 0
